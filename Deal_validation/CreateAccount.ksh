#!/bin/bash

echo "--------- Fetching createAccount Parameters -----------"
echo ""

# Variables
ACCOUNT_NUMBER=$1
CURL_COMMAND=$2

# Function to create account using curl
create_account() {

	echo ""
    echo "Create account starts..."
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
            <msg:id>|-1329354825</msg:id>
            <!--Optional:-->
            <msg:correlationID>?</msg:correlationID>
            <msg:sender>BA</msg:sender>
            <!--Optional:-->
            <msg:originator>BA</msg:originator>
            <msg:replyRequired>true</msg:replyRequired>
            <msg:clazz>com.hns.iag.framework.xml.billing.CreateAccountMsg</msg:clazz>
            <!--Optional:-->
            <msg:payLoad>
            &lt;CreateAccountMsg xmlns="http://www.hns.com/iag/schemas/dssbillingadapter"&gt;
&lt;SAN&gt;'"${ACCOUNT_NUMBER}"'&lt;/SAN&gt;
&lt;Name&gt;
&lt;ns1:FirstName xmlns:ns1="http://www.hns.com/iag/schemas/core"&gt;Deepanshu&lt;/ns1:FirstName&gt;
&lt;ns2:LastName xmlns:ns2="http://www.hns.com/iag/schemas/core"&gt;Anand&lt;/ns2:LastName&gt;
&lt;ns3:Middle xmlns:ns3="http://www.hns.com/iag/schemas/core"&gt;
&lt;/ns3:Middle&gt;
&lt;ns4:Salutation xmlns:ns4="http://www.hns.com/iag/schemas/core"&gt;Mr.&lt;/ns4:Salutation&gt;
&lt;/Name&gt;
&lt;SiteAddress&gt;
&lt;ns5:Street1 xmlns:ns5="http://www.hns.com/iag/schemas/core"&gt;200 Border St LIBERTY PLAZA&lt;/ns5:Street1&gt;
&lt;ns6:Street2 xmlns:ns6="http://www.hns.com/iag/schemas/core"&gt;444 Border St LIBERTY PLAZA&lt;/ns6:Street2&gt;
&lt;ns7:City xmlns:ns7="http://www.hns.com/iag/schemas/core"&gt;East Boston&lt;/ns7:City&gt;
&lt;ns8:County xmlns:ns8="http://www.hns.com/iag/schemas/core"&gt;Montgomery&lt;/ns8:County&gt;
&lt;ns9:Country xmlns:ns9="http://www.hns.com/iag/schemas/core"&gt;US&lt;/ns9:Country&gt;
&lt;ns10:State xmlns:ns10="http://www.hns.com/iag/schemas/core"&gt;MA&lt;/ns10:State&gt;
&lt;ns11:Zip xmlns:ns11="http://www.hns.com/iag/schemas/core"&gt;021281618&lt;/ns11:Zip&gt;
&lt;ns12:IsForcedAddressFlag xmlns:ns12="http://www.hns.com/iag/schemas/core"&gt;false&lt;/ns12:IsForcedAddressFlag&gt;
&lt;/SiteAddress&gt;
&lt;Email&gt;test@test.com&lt;/Email&gt;
&lt;DayPhone&gt;301-009-0998&lt;/DayPhone&gt;
&lt;NightPhone&gt;301-009-0998&lt;/NightPhone&gt;
&lt;Company&gt;Altran&lt;/Company&gt;
&lt;BillType&gt;10001&lt;/BillType&gt;
&lt;BillingName&gt;
&lt;ns13:FirstName xmlns:ns13="http://www.hns.com/iag/schemas/core"&gt;Deepanshu&lt;/ns13:FirstName&gt;
&lt;ns14:LastName xmlns:ns14="http://www.hns.com/iag/schemas/core"&gt;Anand&lt;/ns14:LastName&gt;
&lt;ns15:Middle xmlns:ns15="http://www.hns.com/iag/schemas/core"&gt;&lt;/ns15:Middle&gt;
&lt;ns16:Salutation xmlns:ns16="http://www.hns.com/iag/schemas/core"&gt;Mr.&lt;/ns16:Salutation&gt;
&lt;/BillingName&gt;
&lt;BillingAddress&gt;
&lt;ns17:Street1 xmlns:ns17="http://www.hns.com/iag/schemas/core"&gt;200 Border St LIBERTY PLAZA&lt;/ns17:Street1&gt;
&lt;ns18:Street2 xmlns:ns18="http://www.hns.com/iag/schemas/core"&gt;&lt;/ns18:Street2&gt;
&lt;ns19:City xmlns:ns19="http://www.hns.com/iag/schemas/core"&gt;East Boston&lt;/ns19:City&gt;
&lt;ns20:County xmlns:ns20="http://www.hns.com/iag/schemas/core"&gt;Montgomery&lt;/ns20:County&gt;
&lt;ns21:Country xmlns:ns21="http://www.hns.com/iag/schemas/core"&gt;US&lt;/ns21:Country&gt;
&lt;ns22:State xmlns:ns22="http://www.hns.com/iag/schemas/core"&gt;MD&lt;/ns22:State&gt;
&lt;ns23:Zip xmlns:ns23="http://www.hns.com/iag/schemas/core"&gt;20876&lt;/ns23:Zip&gt;
&lt;ns24:IsForcedAddressFlag xmlns:ns24="http://www.hns.com/iag/schemas/core"&gt;true&lt;/ns24:IsForcedAddressFlag&gt;
&lt;/BillingAddress&gt;
&lt;UserCredential&gt;
&lt;ns31:LoginId xmlns:ns31="http://www.hns.com/iag/schemas/core"&gt;dssadmin&lt;/ns31:LoginId&gt;
&lt;ns32:SessionKey xmlns:ns32="http://www.hns.com/iag/schemas/core"&gt;String&lt;/ns32:SessionKey&gt;
&lt;ns33:Roles xmlns:ns33="http://www.hns.com/iag/schemas/core"&gt;String&lt;/ns33:Roles&gt;
&lt;ns34:Roles xmlns:ns34="http://www.hns.com/iag/schemas/core"&gt;String&lt;/ns34:Roles&gt;
&lt;ns35:AuthorizationFlag xmlns:ns35="http://www.hns.com/iag/schemas/core"&gt;true&lt;/ns35:AuthorizationFlag&gt;
&lt;/UserCredential&gt;
&lt;MAN&gt;LDV&lt;/MAN&gt;
&lt;CustomerLogin&gt;'"${ACCOUNT_NUMBER}"'&lt;/CustomerLogin&gt;
&lt;PlanCode&gt;NCFEE&lt;/PlanCode&gt;
&lt;CustomerType&gt;ENTERPRISE&lt;/CustomerType&gt;
&lt;SerialNumber&gt;98991778&lt;/SerialNumber&gt;
&lt;BilledOutOf&gt;1&lt;/BilledOutOf&gt;
&lt;BillingCycle&gt;0&lt;/BillingCycle&gt;
&lt;BillingCycleDate&gt;0&lt;/BillingCycleDate&gt;
&lt;GLSegmentId&gt;.NAD.KU.ENTERPRISE&lt;/GLSegmentId&gt;
&lt;InvoiceOption&gt;0&lt;/InvoiceOption&gt;
&lt;FederalTaxID&gt;
&lt;/FederalTaxID&gt;
&lt;CustomerSiteID&gt;'"${ACCOUNT_NUMBER}"'&lt;/CustomerSiteID&gt;
&lt;CustomerLocationID&gt;'"${ACCOUNT_NUMBER}"'&lt;/CustomerLocationID&gt;
&lt;HNSLocationID&gt;'"${ACCOUNT_NUMBER}"'&lt;/HNSLocationID&gt;
&lt;/CreateAccountMsg&gt;          
                   </msg:payLoad>
         </msg:message>
      </msg:Process>
   </soapenv:Body>
</soapenv:Envelope>
'
	
	echo ""
	echo "Create account Ends..."
}

# Step 6: Create account - Web Service call
create_account