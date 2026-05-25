#!/bin/bash
echo "Fetching Deal Name to process."
echo "Getting Parameters from config.properties..."
dbdetails="/opt/pin/hns/hns_apps/Deal_validation/config.properties"

if [ -f "$dbdetails" ]; then
    echo "$dbdetails found."
    . "$dbdetails"
    
    echo "driverClassName      = $driverClassName"
    echo "url                  = $url"
    echo "userName             = $userName"
    echo "password             = $password"

else
    echo "$dbdetails not found."
    exit 1
fi

# Function to get the deal name from db to process
get_deal_name(){
    echo "Getting Deal name...."
    deal=$(sqlplus -S "${userName}/${password}@${url}" << MARKER
set wrap off;
set head off;
set linesize 32767;
set serveroutput on;
SELECT dt.name
FROM deal_t dt
WHERE u2d(CREATED_T) > SYSDATE - INTERVAL '1' HOUR;
quit
MARKER
)

    # Trim any extra whitespace from the result and check if deal is empty
    deal=$(echo "$deal" | xargs)  # xargs trims leading/trailing whitespace

    if [ -z "$deal" ]; then
        echo "No Deal to validate. Process stopped."
        exit 1
    else 
        echo "DEAL NAME: ${deal}"
        echo "$deal"  # return the deal name
    fi
}

# Function to get the tax code for a deal
get_tax_code() {
    echo "Getting tax code...."
    deal=$1
	echo "$deal"
	echo "$1"
    taxcode=$(sqlplus -S "${userName}/${password}@${url}" << MARKER
set wrap off;
set head off;
set linesize 32767;
set serveroutput on;
SELECT DISTINCT(rpt.tax_code) 
FROM rate_plan_t rpt, deal_products_t dpt, deal_t dt 
WHERE dt.name = '$deal' 
AND rpt.product_obj_id0 = dpt.product_obj_id0 
AND dpt.obj_id0 = dt.poid_id0;
quit
MARKER
)
    echo "TAX CODE: $taxcode"
    echo "$taxcode"
}

# Function to get the tier count for a deal
get_tier_details() {
    echo "Getting Tier details...."
    deal=$1
	echo "$deal"
	echo "$1"
    tiercount=$(sqlplus -S "${userName}/${password}@${url}" << MARKER
set wrap off;
set head off;
set linesize 32767;
set serveroutput on;
SELECT COUNT(*) 
FROM rate_tiers_t rt, rate_quantity_tiers_t rqt 
WHERE rt.rate_obj_id0 = rqt.obj_id0 
AND rt.OBJ_ID0 IN (SELECT rpt.poid_id0 
                   FROM rate_plan_t rpt, deal_products_t dpt, deal_t dt 
                   WHERE dt.name = '$deal' 
                   AND rpt.product_obj_id0 = dpt.product_obj_id0 
                   AND dpt.obj_id0 = dt.poid_id0);
quit
MARKER
)
    echo "Months: $tiercount"
    echo "$tiercount"
}

# Function to check if a cancel event exists for a deal
is_cancel_event() {
    deal=$1
    echo "Getting Cancel Event...."
	echo "$deal"
	echo "$1"
    iscancelevent=$(sqlplus -S "${userName}/${password}@${url}" << MARKER
set wrap off;
set head off;
set linesize 32767;
set serveroutput on;
SELECT COUNT(*) 
FROM rate_plan_t rpt, deal_products_t dpt, deal_t dt 
WHERE dt.name ='$deal' 
AND rpt.product_obj_id0=dpt.product_obj_id0 
AND dpt.obj_id0=dt.poid_id0 
AND rpt.event_type='/event/billing/product/fee/cancel';
quit
MARKER
)
    echo "Cancel Event: $iscancelevent"
    echo "$iscancelevent"
}

# Function to process deal validation
processdealvalidation() { 
    echo "Process Deal Validation Starts."
    
    # Get deal name
    get_deal_name   # Get the deal name returned by get_deal_name
	echo "deal found"
    # Null check for DEALNAME
    if [ -z "$deal" ]; then
        echo "Error: DEALNAME is null or empty."
        exit 1
    fi
    echo "$deal"
    # Get other details based on the deal
	get_tier_details "$deal"
    get_tax_code "$deal"
    is_cancel_event "$deal"
    echo "Process Deal Validation ends."
	echo "Details for Deal Validation: Deal: $deal tiercount: $tiercount taxcode: $taxcode iscancelevent: $iscancelevent"
	# 
    # Uncomment the line below to call your other script
    # /opt/pin/hns/hns_apps/Deal_validation/DealValidationV2.ksh "$DEALNAME" "$MONTHS" "$TAXCODE" "$ISCANCELEVENT"
}

# Call the processdealvalidation function
processdealvalidation
