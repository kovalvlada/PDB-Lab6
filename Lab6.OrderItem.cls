Class Lab6.OrderItem Extends %Persistent
{

Property Quantity As %Integer(MAXVAL = 100, MINVAL = 1) [ Required ];

Property Product As Lab6.Product [ Required ];

Relationship ParentOrder As Lab6.Order [ Cardinality = parent, Inverse = Items ];

/// Запит із неявним з'єднанням (->) через два рівні
Query ListOrderDetails() As %SQLQuery(CONTAINID = 1)
{
    SELECT ID, ParentOrder->Customer->Email AS Client, Product->Name AS ProductName, Quantity, Product->Price AS UnitPrice
    FROM Lab6.OrderItem
}

Storage Default
{
<Data name="OrderItemDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>Quantity</Value>
</Value>
<Value name="3">
<Value>Product</Value>
</Value>
</Data>
<DataLocation>{%%PARENT}("Lab6.Order.Items")</DataLocation>
<DefaultData>OrderItemDefaultData</DefaultData>
<IdLocation>^Lab6.OrderC("Items")</IdLocation>
<IndexLocation>^Lab6.OrderItemI</IndexLocation>
<StreamLocation>^Lab6.OrderItemS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
