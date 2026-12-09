Class Lab6.Customer Extends Lab6.BaseEntity
{

Property Email As %String [ Required ];

Property ShippingAddress As Lab6.Address;

Index EmailIdx On Email [ Unique ];

/// Запит із аргументом (фільтрація за містом вбудованого об'єкта)
Query FindByCity(pCity As %String) As %SQLQuery(CONTAINID = 1)
{
    SELECT ID, Email, ShippingAddress_City, ShippingAddress_Street
    FROM Lab6.Customer
    WHERE ShippingAddress_City = :pCity
}

Storage Default
{
<Data name="CustomerDefaultData">
<Subscript>"Customer"</Subscript>
<Value name="1">
<Value>Email</Value>
</Value>
<Value name="2">
<Value>ShippingAddress</Value>
</Value>
</Data>
<DefaultData>CustomerDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
