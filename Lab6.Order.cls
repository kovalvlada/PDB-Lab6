Class Lab6.Order Extends Lab6.BaseEntity
{

Property OrderDate As %TimeStamp;

Property Status As %String(VALUELIST = ",Pending,Processing,Shipped,Delivered") [ InitialExpression = "Pending" ];

Property Customer As Lab6.Customer [ Required ];

Relationship Items As Lab6.OrderItem [ Cardinality = children, Inverse = ParentOrder ];

/// Запит із неявним з'єднанням (->) до клієнта
Query ListOrdersByCustomer(pEmail As %String) As %SQLQuery(CONTAINID = 1)
{
    SELECT ID, OrderDate, Status, Customer->Email AS CustomerEmail, Customer->ShippingAddress_City AS City
    FROM Lab6.Order
    WHERE Customer->Email = :pEmail
}

Storage Default
{
<Data name="OrderDefaultData">
<Subscript>"Order"</Subscript>
<Value name="1">
<Value>OrderDate</Value>
</Value>
<Value name="2">
<Value>Status</Value>
</Value>
<Value name="3">
<Value>Customer</Value>
</Value>
</Data>
<DefaultData>OrderDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
