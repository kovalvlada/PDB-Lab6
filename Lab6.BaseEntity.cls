Class Lab6.BaseEntity Extends %Persistent [ Abstract ]
{

/// Загальний COS-запит на основі %Query (виводить список ID та класів)
Query GetEntitySummary() As %Query(ROWSPEC = "Id:%String,ClassName:%String") [ SqlProc ]
{
}

ClassMethod GetEntitySummaryExecute(ByRef qHandle As %Binary) As %Status
{
    Set qHandle = ""
    Quit $$$OK
}

ClassMethod GetEntitySummaryFetch(ByRef qHandle As %Binary, ByRef Row As %List, ByRef AtEnd As %Integer = 0) As %Status
{
    Set qHandle = $Order(^Lab6.CategoryD(qHandle))
    If qHandle = "" {
        Set AtEnd = 1
        Set Row = ""
        Quit $$$OK
    }
    Set Row = $ListBuild(qHandle, "Lab6.Category")
    Quit $$$OK
}

ClassMethod GetEntitySummaryClose(ByRef qHandle As %Binary) As %Status
{
    Kill qHandle
    Quit $$$OK
}

Storage Default
{
<Data name="BaseEntityDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
</Data>
<DataLocation>^Lab6.BaseEntityD</DataLocation>
<DefaultData>BaseEntityDefaultData</DefaultData>
<IdLocation>^Lab6.BaseEntityD</IdLocation>
<IndexLocation>^Lab6.BaseEntityI</IndexLocation>
<StreamLocation>^Lab6.BaseEntityS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
