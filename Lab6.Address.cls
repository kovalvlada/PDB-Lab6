Class Lab6.Address Extends %SerialObject
{

Property Street As %String(MAXLEN = 100, MINLEN = 5) [ Required ];

Property City As %String(MAXLEN = 50, MINLEN = 2) [ Required ];

Storage Default
{
<Data name="AddressState">
<Value name="1">
<Value>Street</Value>
</Value>
<Value name="2">
<Value>City</Value>
</Value>
</Data>
<State>AddressState</State>
<StreamLocation>^Lab6.AddressS</StreamLocation>
<Type>%Storage.Serial</Type>
}

}
