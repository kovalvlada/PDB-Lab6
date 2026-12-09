Class Lab6.Category Extends Lab6.BaseEntity
{

Property Name As %String(MAXLEN = 50) [ Required ];

Property ParentCategory As Lab6.Category;

/// Запит з неявним з'єднанням (->) до батьківської категорії
Query ListCategoriesWithParent() As %SQLQuery(CONTAINID = 1)
{
    SELECT ID, Name, ParentCategory->Name AS ParentName
    FROM Lab6.Category
}

Storage Default
{
<Data name="CategoryDefaultData">
<Subscript>"Category"</Subscript>
<Value name="1">
<Value>Name</Value>
</Value>
<Value name="2">
<Value>ParentCategory</Value>
</Value>
</Data>
<DefaultData>CategoryDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
