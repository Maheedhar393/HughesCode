#!/bin/bash

echo "--------- Fetching PurchaseDeal Parameters -----------"
echo ""

# Variables
ACCOUNT_NUMBER=$1
CURL_COMMAND=$2
ORDER_ID=$3
SUBSCRIPTION_ID=$4
DEAL_NAME=$5

# Function to purchase deal using curl
purchase_deal() {
    echo ""
    echo "Purchase deal start..."
    echo ""
    curl ${CURL_COMMAND} \
    -H 'Content-Type: text/xml' \
    -d '
    <soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:msg="http://msgcontrollerservice.bits.hughes.com">
<soapenv:Header/>
<soapenv:Body>
<msg:Process>
<msg:destination>NONPCIEBFW</msg:destination>
<msg:message>
<!--Optional:-->
<msg:id>1111</msg:id>
<!--Optional:-->
<msg:correlationID>11</msg:correlationID>
<msg:sender>BA</msg:sender>
<!--Optional:-->
<msg:originator>BA</msg:originator>
<msg:replyRequired>true</msg:replyRequired>
<msg:clazz>com.hns.iag.framework.xml.billing.PurchaseDealMsg</msg:clazz>
<!--Optional:-->
<msg:payLoad>&lt;PurchaseDealMsg xmlns=&quot;http://www.hns.com/iag/schemas/dssbilling&quot; xmlns:core=&quot;http://www.hns.com/iag/schemas/core&quot; xmlns:xsi=&quot;http://www.w3.org/2001/XMLSchema-instance&quot; xsi:schemaLocation=&quot;http://www.hns.com/iag/schemas/dssbilling
D:\Altova\XMLSPY~1\Billing.xsd&quot;&gt;
&lt;OrderId&gt;'"${ORDER_ID}"'&lt;/OrderId&gt;
&lt;CRMOrderType&gt;Install&lt;/CRMOrderType&gt;
&lt;CRMOrderSubType&gt;Conversion&lt;/CRMOrderSubType&gt;
&lt;SAN&gt;'"${ACCOUNT_NUMBER}"'&lt;/SAN&gt;
&lt;PurchaseDealList&gt;
&lt;SubscriptionId&gt;'"${SUBSCRIPTION_ID}"'&lt;/SubscriptionId&gt;
&lt;DealName&gt;'"${DEAL_NAME}"'&lt;/DealName&gt;
&lt;CustomerLogin&gt;'"${ACCOUNT_NUMBER}"'&lt;/CustomerLogin&gt;
&lt;ServiceDealName&gt;'"${DEAL_NAME}"'&lt;/ServiceDealName&gt;
&lt;SponsorshipFlag&gt;false&lt;/SponsorshipFlag&gt;
&lt;Quantity&gt;1&lt;/Quantity&gt;
&lt;CommitmentPeriod&gt;0&lt;/CommitmentPeriod&gt;
&lt;DealType&gt;2&lt;/DealType&gt;
&lt;DealGroup&gt;
&lt;CurrentGroupCount&gt;1&lt;/CurrentGroupCount&gt;
&lt;TotalGroupCount&gt;1&lt;/TotalGroupCount&gt;
&lt;/DealGroup&gt;
&lt;PayKeyCode&gt;String&lt;/PayKeyCode&gt;
&lt;InvoiceId&gt;LDV_INV_ID&lt;/InvoiceId&gt;
&lt;WBS&gt;12345&lt;/WBS&gt;
&lt;ALUProductName&gt;IP2&lt;/ALUProductName&gt;
&lt;InvoiceDescription&gt;RECURRING IP2 Purchase&lt;/InvoiceDescription&gt;
&lt;IsHold&gt;false&lt;/IsHold&gt;
&lt;ProductCode&gt;PRD&lt;/ProductCode&gt;
&lt;ProductType&gt;PRD_IP&lt;/ProductType&gt;
&lt;ProductGrouping&gt;PRD_GR&lt;/ProductGrouping&gt;
&lt;OrderedSiteType&gt;79&lt;/OrderedSiteType&gt;
&lt;ProductFamily&gt; &lt;/ProductFamily&gt;
&lt;NAPSource&gt; &lt;/NAPSource&gt;
&lt;NAPSubType&gt; &lt;/NAPSubType&gt;
&lt;OrderedUplinkSpeed&gt; &lt;/OrderedUplinkSpeed&gt;
&lt;OrderedDownlinkSpeed&gt; &lt;/OrderedDownlinkSpeed&gt;
&lt;NAPCircuitId&gt; &lt;/NAPCircuitId&gt;
&lt;/PurchaseDealList&gt;
&lt;SponsorMAN&gt;&lt;/SponsorMAN&gt;
&lt;UserCredential&gt;
&lt;core:LoginId&gt;String&lt;/core:LoginId&gt;
&lt;core:SessionKey&gt;String&lt;/core:SessionKey&gt;
&lt;core:Roles&gt;String&lt;/core:Roles&gt;
&lt;core:SiteCodes&gt;String&lt;/core:SiteCodes&gt;
&lt;core:AuthorizationFlag&gt;1&lt;/core:AuthorizationFlag&gt;
&lt;/UserCredential&gt;
&lt;ESN&gt;String&lt;/ESN&gt;
&lt;GLSegmentId&gt;.NAD.KU.ENTERPRISE&lt;/GLSegmentId&gt;
&lt;ExtraParameter&gt;0&lt;/ExtraParameter&gt;
&lt;/PurchaseDealMsg&gt;
</msg:payLoad>
</msg:message>
</msg:Process>
</soapenv:Body>
</soapenv:Envelope>'  

    echo ""
    echo "Purchase deal end..."
}


# Purchase Deal - Web Service call
purchase_deal
