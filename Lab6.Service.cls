Class Lab6.Service Extends %RegisteredObject
{

/// 1. Аналог скрипту створення об'єктів з Практики 4 (також запускає тригер на Product)
ClassMethod SeedData() As %Status
{
    Do ##class(Lab6.OrderItem).%KillExtent()
    Do ##class(Lab6.Order).%KillExtent()
    Do ##class(Lab6.Product).%KillExtent()
    Do ##class(Lab6.Customer).%KillExtent()
    Do ##class(Lab6.Category).%KillExtent()
    Kill ^Lab6.AuditLog

    // Категорії
    Set electronics = ##class(Lab6.Category).%New()
    Set electronics.Name = "Електроніка"
    Do electronics.%Save()

    Set laptops = ##class(Lab6.Category).%New()
    Set laptops.Name = "Ноутбуки"
    Set laptops.ParentCategory = electronics
    Do laptops.%Save()

    Set phones = ##class(Lab6.Category).%New()
    Set phones.Name = "Смартфони"
    Set phones.ParentCategory = electronics
    Do phones.%Save()

    // Товари (при збереженні спрацює PriceAuditTrigger!)
    Set prod1 = ##class(Lab6.Product).%New()
    Set prod1.Name = "MacBook Pro 16"
    Set prod1.Price = 99999.99
    Do prod1.Tags.Insert("Apple")
    Do prod1.Tags.Insert("Laptop")
    Set prod1.Category = laptops
    Do prod1.%Save()

    Set prod2 = ##class(Lab6.Product).%New()
    Set prod2.Name = "Samsung Galaxy S24"
    Set prod2.Price = 45000.00
    Do prod2.Tags.Insert("Samsung")
    Do prod2.Tags.Insert("Phone")
    Set prod2.Category = phones
    Do prod2.%Save()

    // Клієнти
    Set cust1 = ##class(Lab6.Customer).%New()
    Set cust1.Email = "vladyslava@example.com"
    Set cust1.ShippingAddress.City = "Київ"
    Set cust1.ShippingAddress.Street = "вул. Хрещатик, 1"
    Do cust1.%Save()

    Set cust2 = ##class(Lab6.Customer).%New()
    Set cust2.Email = "alex@example.com"
    Set cust2.ShippingAddress.City = "Львів"
    Set cust2.ShippingAddress.Street = "просп. Свободи, 10"
    Do cust2.%Save()

    // Замовлення та позиції
    Set order1 = ##class(Lab6.Order).%New()
    Set order1.Customer = cust1
    Set order1.OrderDate = $ZDateTime($Horolog, 3)
    Set order1.Status = "Processing"

    Set item1 = ##class(Lab6.OrderItem).%New()
    Set item1.Product = prod1
    Set item1.Quantity = 1
    Set item1.ParentOrder = order1
    Do order1.%Save()

    Write "Дані з Практики 4 успішно створені!", !
    Quit $$$OK
}

/// 2. Простий вбудований SQL + неявне з'єднання (->)
ClassMethod GetProductCategorySimpleSQL(pProductName As %String)
{
    New catName, price
    &sql(SELECT Category->Name, Price INTO :catName, :price
         FROM Lab6.Product
         WHERE Name = :pProductName)
    If SQLCODE = 0 {
        Write "Вбудований SQL: Товар '", pProductName, "' належить до категорії '", catName, "', ціна: ", price, !
    } Else {
        Write "Товар не знайдено (SQLCODE=", SQLCODE, ")", !
    }
}

/// 3. Курсорний вбудований SQL + неявне з'єднання (->)
ClassMethod PrintOrdersCursorSQL()
{
    New orderId, email, city, status
    &sql(DECLARE OrderCur CURSOR FOR
         SELECT ID, Customer->Email, Customer->ShippingAddress_City, Status
         INTO :orderId, :email, :city, :status
         FROM Lab6.Order)
    &sql(OPEN OrderCur)
    Write "--- Курсорний SQL (Замовлення) ---", !
    For {
        &sql(FETCH OrderCur)
        Quit:SQLCODE'=0
        Write "Замовлення #", orderId, " | Клієнт: ", email, " (", city, ") | Статус: ", status, !
    }
    &sql(CLOSE OrderCur)
}

/// 4. Динамічний SQL (%SQL.Statement) + неявне з'єднання (->)
ClassMethod RunDynamicSQL(pMinPrice As %Numeric = 1000)
{
    Set sql = "SELECT Name, Price, Category->Name AS Cat FROM Lab6.Product WHERE Price > ?"
    Set stmt = ##class(%SQL.Statement).%New()
    Set sc = stmt.%Prepare(sql)
    If $$$ISERR(sc) { Do $System.OBJ.DisplayError(sc) Quit }
    
    Set rset = stmt.%Execute(pMinPrice)
    Write "--- Динамічний SQL (Товари дорожчі за ", pMinPrice, ") ---", !
    While rset.%Next() {
        Write "Товар: ", rset.%Get("Name"), " | Ціна: ", rset.%Get("Price"), " | Категорія: ", rset.%Get("Cat"), !
    }
}

}
