#!/bin/bash
echo "Deal Validation Script Execution Starts..."| tee -a $LOG_FILE
echo ""

echo "Getting Parameters from config.properties..."| tee -a $LOG_FILE
param="/opt/pin/hns/hns_apps/Deal_validation/config.properties"

if [ -f "$param" ]; then
    echo "$param found."
    . $param
	
	echo "curlCommand 		= " $curlCommand
	#echo "gLSegmentId 		= " $gLSegmentId
	echo "months_back 		= " $months_back
	
	echo "csvOutput 		= " $csvOutput
	echo "dateCmdDir 		= " $dateCmdDir
	echo "logFile 			= " $logFile
	echo "accountNumberPrefix"	= " $accountNumberPrefix
	echo "accountNumberSuffix"	= " $accountNumberSuffix
	echo "dealName 			= " $dealName
	echo "taxCode 			= " $taxCode
	echo "percentage 		= " $percentage
	 
	echo "driverClassName 		= " $driverClassName
	echo "url 			= " $url
	echo "userName 			= " $userName
	echo "password 			= " $password

else
    echo "$param not found."
fi

# Variables

ACCOUNT_PREFIX=$accountNumberPrefix
ACCOUNT_SUFFIX=$accountNumberSuffix
CURL_COMMAND=$curlCommand
GL_SEGMENT_ID=$gLSegmentId
MONTHS_BACK=$months_back
DEAL_NAME=$dealName
TAX_CODE=$taxCode
TAX_PERCENT=$percentage
DRIVER_CLASS_NAME=$driverClassName
URL=$url
USER_NAME=$userName
PASSWORD=$password

# CSV output file
CSV_OUTPUT=$csvOutput

# Directory for executing date-related commands
DATE_CMD_DIR=$dateCmdDir

# Output log file
LOG_FILE=$logFile

# Redirect all output to log file
#exec > >(tee -a "$LOG_FILE")
#exec 2>&1

#################################################################################################

# Function to check date in BRM pvt date
check_date() {
    cd $DATE_CMD_DIR
    pin_virtual_time
}

# Function to change date in BRM pvt date
change_date() {
    local days="$1"
    cd $DATE_CMD_DIR
    cpv "$days"
}

# Function to reset date to current date in BRM
reset_date() {
    cd $DATE_CMD_DIR
    pin_virtual_time -m 0
}

get_current_day() {
    cd '/opt/pin/hns/brm/conf/sys/test'
    # Extract the date from the pin_virtual_time output
    pin_virtual_time | awk '{print $4, $5, $6}' | xargs -I{} date -d "{}" '+%-d'
}

# Function to confirm date in Billing DB
confirm_db_date() {
echo ""
echo "Checking DB date..."
output=`sqlplus -S ${userName}/${password}@${url} << MARKER
set wrap off;
set head off;
set linesize 32767;
set serveroutput on;
select pin_virtual_time from dual;
quit
MARKER`

echo "Current DB date: " ${output}


}
# Function to update date in Billing DB
update_db_date() {
echo ""
    echo "Updating date in DB..."
output=`sqlplus -S ${userName}/${password}@${url} << MARKER
set wrap off;
set head off;
set linesize 32767;
set serveroutput on;
UPDATE PIN_VIRTUAL_TIME_T SET offset = 0;
quit
MARKER`

echo "Updated DB date: " ${output}

}
# Function to create account
create_account() {
	acc_num=$1
	curl_cmd=$2
    /opt/pin/hns/hns_apps/Deal_validation/CreateAccount.ksh "$acc_num" "$curl_cmd"
}

# Function to update tax percentage in DB
update_tax_percentage() {

acc_num=$1
perc=$2
tc=$3

echo ""
    echo "Updating tax percentage for the account..."
echo ""
    output=$(sqlplus -S ${userName}/${password}@${url} <<MARKER
set wrap off
set head off
set linesize 32767;
set serveroutput on;
update hns_excise_tax_cfg_t
set PERCENTAGE = '${perc}'
where TAXCODE ='${tc}'
and ACCOUNT_OBJ_ID0 in (select poid_id0 from account_t where ACCOUNT_NO like '${acc_num}');
commit;
quit
MARKER
)
    echo "TAX percentage updated Successfully: ${output}"
}

# Function to purchase deal and update instance id in requiredParams.properties file
purchase_update() {
	acc_num=$1
	curl_cmd=$2
	ordr_id=$3
	sbs_id=$4
	dl_name=$5
    /opt/pin/hns/hns_apps/Deal_validation/PurchaseDeal.ksh "$acc_num" "$curl_cmd" "$ordr_id" "$sbs_id" "$dl_name" 
}

# Function to cancel deal
cancel_deal() { 
	acc_num=$1
	curl_cmd=$2
	deal_Name=$3
	instance_id=$4
    /opt/pin/hns/hns_apps/Deal_validation/CancelDeal.ksh "$acc_num" "$curl_cmd" "$deal_Name" "$instance_id"   
}

# Function to generate bill
generate_bill() {
    acc_num=$1
    ./runbill.ksh "$acc_num"
	#./runbill.ksh "LDV"
}

# Function to pull invoice data from DB (first query)
pull_invoice_data1() {

	acc_num=$1

	output1=$(sqlplus -S ${userName}/${password}@${url} <<MARKER
	set wrap off
	set head off
	set linesize 32767
	set serveroutput on
	set colsep ","
	SELECT a.account_no, u2d(b.start_t), u2d(b.end_t), b.DUE, b.TOTAL_DUE, b.current_total, b.subords_total, b.ADJUSTED, b.TRANSFERRED, b.BILL_NO, b.PARENT_ID0, B.NAME 
	FROM ACCOUNT_T A, BILL_T B 
	WHERE A.POID_ID0 = B.ACCOUNT_OBJ_ID0 
	AND a.account_no = '${acc_num}' 
	ORDER BY b.end_t DESC;
	quit
MARKER
)

    echo "Invoice details for query 1:"
    echo "${output1}"

    # Write to CSV
    echo "ACCOUNT_NO,U2D(B.START_T),U2D(B.END_T),DUE,TOTAL_DUE,CURRENT_TOTAL,SUBORDS_TOTAL,ADJUSTED,TRANSFERRED,BILL_NO,PARENT_ID0,NAME" >> $CSV_OUTPUT
    echo "$output1" | sed '/^$/d' >> $CSV_OUTPUT  # Remove empty lines
    echo "" >> $CSV_OUTPUT  # Add a blank line between tables
}

# Function to pull invoice data from DB (second query)
pull_invoice_data2() {

	acc_num=$1

    output2=$(sqlplus -S ${userName}/${password}@${url} <<MARKER
	set wrap off
	set head off
	set linesize 32767
	set serveroutput on
	set colsep ","
	SELECT p2a(E.Account_OBJ_ID0) Account_NO, E.POID_TYPE Event, U2D(e.start_t), U2D(e.end_t), AMOUNT, RESOURCE_ID, RATE_TAG, eb.percent 
	FROM EVENT_BAL_IMPACTS_T EB, EVENT_T E 
	WHERE E.ACCOUNT_OBJ_ID0 = (SELECT POID_ID0 FROM ACCOUNT_T WHERE ACCOUNT_NO = '${acc_num}') 
	AND E.POID_ID0 = EB.OBJ_ID0 
	ORDER BY E.CREATED_T DESC;
	quit
MARKER
)

    echo "Invoice details for query 2:"
    echo "${output2}"

    # Append to CSV
    echo "ACCOUNT_NO,EVENT,U2D(E.START_T),U2D(E.END_T),AMOUNT,RESOURCE_ID,RATE_TAG,PERCENT" >> $CSV_OUTPUT
    echo "$output2" | sed '/^$/d' >> $CSV_OUTPUT  # Remove empty lines
    echo "" >> $CSV_OUTPUT  # Add a blank line between tables
}

# Function to get instance id from DB
get_instance_id() {

	ordr_Id=$1
	subs_Id=$2
	
	echo "ordr_Id: ${ordr_Id}"
	echo "subs_Id: ${subs_Id}"

    INSTANCE_ID=$(sqlplus -S ${userName}/${password}@${url} <<MARKER
	set wrap off
	set head off
	set linesize 32767
	set serveroutput on
	set colsep ","		
	select TO_CHAR(INSTANCEID) from PURCHASE_ORDER_INFO_T where ORDERID='${ordr_Id}' AND SOID='${subs_Id}';
	quit
MARKER
)

    
    #echo "INSTANCE_ID: ${INSTANCE_ID}"
	if [ -z "$INSTANCE_ID" ]
    then
        echo "No rows were selected. Please check your input or database."
    else
        INSTANCE_ID_DECIMAL=$(printf "%.0f" $INSTANCE_ID)
        echo "INSTANCE_ID: ${INSTANCE_ID_DECIMAL}"
    fi
}

# Function to get the current date
get_current_date() {
    cd $DATE_CMD_DIR
    # Extract the date from the pin_virtual_time output
    pin_virtual_time | awk '{print $4, $5, $6}' | xargs -I{} date -d "{}" '+%Y-%m-%d'
}

# Function to change date back by a number of months and set to the first of that month
change_date_by_months() {
    local months="$1"
    
    # Get the current date in the required format
    local current_date
    current_date=$(get_current_date)
    
    # Calculate the target date (first of the target month)
    local target_date
    target_date=$(date -d "$current_date -$months month" '+%Y-%m-01')
    
    # Calculate the difference in days from the current date to the target date
    local diff_days
    diff_days=$(( ( $(date -d "$current_date" '+%s') - $(date -d "$target_date" '+%s') ) / 86400 ))

    # Adjust the date using the existing change_date function
    change_date "-$diff_days"

    # Print the target date for verification
    echo "Target date set to: $target_date"
}

# Function to move to the middle of the month (15th)
move_to_middle_of_month() {
    # Move to the 15th day of the current month
    # Put some condition and loop till date is met to 15 of that month

    DATE=$(get_current_day)
 
    while [[ $DATE -ne 15 ]]; do
        if [[ $DATE -eq 15 ]]; then
            break
        elif [[ $DATE -lt 15 ]]; then
            change_date 1
            DATE=$(get_current_day) # Update the date after changing it
        elif [[ $DATE -gt 15 ]]; then
            change_date -1
            DATE=$(get_current_day) # Update the date after changing it
        fi
    done
}

# Function to move to the first of the next month
move_to_first_of_next_month() {
    # Get the current date in the required format
    local current_date
    current_date=$(get_current_date)
    
    # Calculate the first day of the next month
    local first_of_next_month
    first_of_next_month=$(date -d "$(date -d "$current_date" '+%Y-%m-01') +1 month" '+%Y-%m-01')
    
    # Calculate the difference in days from the current date to the first day of the next month
    local diff_days
    diff_days=$(( ( $(date -d "$first_of_next_month" '+%s') - $(date -d "$current_date" '+%s') ) / 86400 ))

    # Adjust the date using the existing change_date function
    change_date "$diff_days"

    # Print the target date for verification
    echo "Moved to first of next month date: $first_of_next_month"
}

# Define a new function generate_account_details
generate_account_details() {
    local i=$1
    echo "accountNumberSuffixStart: ${accountNumberSuffix}"
    ((accNumberSuffix=10#$accountNumberSuffix+i))
    echo "accountNumberSuffix: $accNumberSuffix"
    prefix=$accountNumberPrefix
    echo "prefix: $prefix"
    suffix=$(printf "%03d" $accNumberSuffix)
    echo "suffix: $suffix"

    #Acount number will be captured below
    account_number="${prefix}$(date +%d%m%Y)${suffix}" # Format account number (e.g., DSS01072024001, DSS01072024002, ...)
    echo "account_number after generate initial Account Number: $account_number"

    # Generate the subscriptionId and orderId by incrementing the last digit by 2
    incremented_suffix_for_subscription_id=$(printf "%03d" $((10#$suffix + 1)))
    subscription_id="$(date +%d%m%Y)${incremented_suffix_for_subscription_id}"
    echo "subscription_id after generate initial Subscription Id: $subscription_id"
    
    incremented_suffix_for_order_id=$(printf "%03d" $((10#$suffix + 2)))
    order_id="$(date +%d%m%Y)${incremented_suffix_for_order_id}"
    echo "order_id after generate initial Order Id: $order_id"
}



###############################################################################
echo "Resetting BRM to Current date..."| tee -a $LOG_FILE
reset_date
check_date

echo ""

echo "Resetting DB date to Current date..."| tee -a $LOG_FILE
confirm_db_date
update_db_date
confirm_db_date
check_date

echo ""

echo "Changing date back to required number of months..."| tee -a $LOG_FILE
change_date_by_months "$MONTHS_BACK" 
check_date

echo ""

# Define the number of accounts/months
num_accounts=$months_back
months=$months_back

# Check if num_accounts is more than one and events is 'Product Cancel Fee Event'
if [[ $num_accounts -gt 1 && "$events" == "Product Cancel Fee Event" ]]
then
    # Loop over the number of accounts for creation, update and purchase
    for ((i=0; i<=num_accounts; i++))
    do
        # Call the new function
echo "Generating Account details..."| tee -a $LOG_FILE 
        generate_account_details $i
echo "create account, update tax and purchase deal $i"| tee -a $LOG_FILE
        # Call the functions with the account number, subscriptionId, and orderId as arguments
        echo "account number - $account_number"
        create_account "$account_number" "$curlCommand"
        #update_tax_percentage "$account_number" "$percentage" "$taxCode"

        
 # Check if taxCode and percentage are set before calling update_tax_percentage
        if [[ -n "$taxCode" && -n "$percentage" ]]; then
            update_tax_percentage "$account_number" "$percentage" "$taxCode"
        else
            echo "Tax code or percentage not set. Skipping tax update for account $account_number." | tee -a $LOG_FILE
        fi


        purchase_update "$account_number" "$curlCommand" "$order_id" "$subscription_id" "$dealName"
    done
	

	#Delay before performing cancel deal
	sleep "$delay"

    # Loop over the number of accounts for cancellation
    for ((i=0; i<=num_accounts; i++))
    do
        # Call the new function to get the account details
echo "Fetching account details"| tee -a $LOG_FILE
        generate_account_details $i
echo "performing Cancel deal for the account $i"| tee -a $LOG_FILE
        # Call Change date,cancelDeal,performBill
        echo "account number - $account_number"| tee -a $LOG_FILE
		check_date
		move_to_middle_of_month
		echo "Perform cancel deal for account $i..."| tee -a $LOG_FILE
		get_instance_id "$order_id" "$subscription_id"
		echo "INSTANCE_ID: ${INSTANCE_ID_DECIMAL}"| tee -a $LOG_FILE
		cancel_deal "$account_number" "$curlCommand" "$dealName" "$INSTANCE_ID_DECIMAL"
		move_to_first_of_next_month
		check_date
		echo "Perform BILL for account $i.."| tee -a $LOG_FILE
		generate_bill "$account_number"

            	echo "$dealName" >> $CSV_OUTPUT
            	echo "Billing Run for $i Month" >> $CSV_OUTPUT

		pull_invoice_data1 "$account_number"
		pull_invoice_data2 "$account_number"
    done
else
    if [[ "$events" == "Monthly Cycle Forward Event" ]]
    then

	# Call the function to generate account details
        generate_account_details 1

        echo "account number - $account_number"
        create_account "$account_number" "$curlCommand"
        update_tax_percentage "$account_number" "$percentage" "$taxCode"
        purchase_update "$account_number" "$curlCommand" "$order_id" "$subscription_id" "$dealName"
   
 
        for ((i=0; i<=months; i++)) 
        do
	
	    check_date
            # Move to 1st of next month
            move_to_first_of_next_month
            check_date

            # Generate bill for the current month
            generate_bill "$account_number"
			#generate_bill

            # Get invoice data for the current month 
            echo "$dealName" >> $CSV_OUTPUT
            echo "Billing Run for $i Month" >> $CSV_OUTPUT

	    pull_invoice_data1 "$account_number"
            pull_invoice_data2 "$account_number"

echo "Bill done for month $month..."| tee -a $LOG_FILE
        done
    fi
fi
################################################################################
echo ""

echo "Resetting BRM date to Current date..."| tee -a $LOG_FILE
reset_date
check_date

echo ""

echo "Resetting DB date to Current date..."| tee -a $LOG_FILE
update_db_date
confirm_db_date
check_date

echo ""

echo "SCRIPT EXECUTION ENDS..."| tee -a $LOG_FILE