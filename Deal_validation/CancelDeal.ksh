#!/bin/bash
 
echo "---------Perform Cancel Deal  -----------"
echo ""

# Variables
ACCOUNT_NUMBER=$1
CURL_COMMAND=$2
DEAL_NAME=$3
INSTANCE_ID=$4

#ACCOUNT_NUMBER=DSS27062024306
#CURL_COMMAND='-X POST http://10.10.30.222:8080/SDS/BFW/MsgControllerService'
#DEAL_NAME='Equipment Lease 36 Month Commitment Op ($29.51)'
#INSTANCE_ID=17600237884220
 

echo "CancelDeal for $ACCOUNT_NUMBER with Instance ID $INSTANCE_ID"

# Function to cancel deal using curl
cancel_deal() {
 
    echo "Cancel Deal Starts..."
    echo ""

    curl ${CURL_COMMAND} \
    -H 'Content-Type: text/xml' \
    -d '
	<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:msg="http://msgcontrollerservice.bits.hughes.com">
	   <soapenv:Header/>
	   <soapenv:Body>
		   <msg:Process>
			   <msg:destination>NONPCICBFW</msg:destination>
			   <msg:message>
				   <!--Optional:-->
				   <msg:id>|-1329354825</msg:id>
				   <!--Optional:-->
				   <msg:correlationID>?</msg:correlationID>
				   <msg:sender>BA</msg:sender>
				   <!--Optional:-->
				   <msg:originator>BA</msg:originator>
				   <msg:replyRequired>true</msg:replyRequired>
				   <msg:clazz>com.hns.iag.framework.xml.billing.CancelDealMsg</msg:clazz>
				   <!--Optional:-->
				   <msg:payLoad>
					   <![CDATA[<CancelDealMsg xmlns="http://www.hns.com/iag/schemas/dssbilling">
						   <SAN>'"$ACCOUNT_NUMBER"'</SAN>
						   <CancelDealList>
							   <DealName>'"$DEAL_NAME"'</DealName>
							   <InstanceId>'$INSTANCE_ID'</InstanceId>
							   <TerminationCharge>0.0</TerminationCharge>
						   </CancelDealList>
						   <LegacyCustomer>true</LegacyCustomer>
						   <CancelReason>1</CancelReason>
					   </CancelDealMsg>]]>
				   </msg:payLoad>
			   </msg:message>
		   </msg:Process>
	   </soapenv:Body>
	</soapenv:Envelope>'
	
    echo ""
	echo "Cancel Deal Ends..."
}
 
# Step 6: Cancel Deal - Web Service call
cancel_deal