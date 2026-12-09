Class Lab6.Product Extends %Persistent
{

Property Name As %String(MAXLEN = 100, MINLEN = 3) [ Required ];

Property Price As %Numeric(MAXVAL = 100000, MINVAL = 0.01, SCALE = 2);

Property Tags As list Of %String;

Property ProductImageData As %Stream.GlobalBinary;

Property Category As Lab6.Category [ Required ];

/// Змінений унікальний індекс на IDKEY
Index NameIdx On Name [ IdKey, Unique ];

/// Запит із неявним з'єднанням (->) та аргументом мінімальної ціни
Query GetExpensiveProducts(pMinPrice As %Numeric = 0) As %SQLQuery(CONTAINID = 1)
{
    SELECT ID, Name, Price, Category->Name AS CategoryName, Category->ParentCategory->Name AS RootCategory
    FROM Lab6.Product
    WHERE Price >= :pMinPrice
    ORDER BY Price DESC
}

/// Тригер при вставці або оновленні товару (логує подію в глобал ^Lab6.AuditLog)
Trigger PriceAuditTrigger [ Event = INSERT/UPDATE, Language = objectscript, Time = AFTER ]
{
    Set ^Lab6.AuditLog($Increment(^Lab6.AuditLog)) = $ZDateTime($Horolog, 3) _ " | Збережено товар: " _ {Name} _ " (Ціна: " _ {Price} _ ")"
}

Storage Default
{
<Data name="ProductDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>Price</Value>
</Value>
<Value name="3">
<Value>Tags</Value>
</Value>
<Value name="4">
<Value>ProductImageData</Value>
</Value>
<Value name="5">
<Value>Category</Value>
</Value>
</Data>
<DataLocation>^Lab6.ProductD</DataLocation>
<DefaultData>ProductDefaultData</DefaultData>
<IdLocation>^Lab6.ProductD</IdLocation>
<IndexLocation>^Lab6.ProductI</IndexLocation>
<StreamLocation>^Lab6.ProductS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
