using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using Microsoft.EntityFrameworkCore;

namespace Lab4;

#region Енуми та Вкладені класи (Complex Type / Embedded)

public enum OrderStatus
{
    Pending,
    Processing,
    Shipped,
    Delivered
}

// Embedded клас Address з вашої діаграми
[Owned]
public class Address
{
    [Required]
    public string Street { get; set; } = string.Empty;

    [Required]
    public string City { get; set; } = string.Empty;
}

#endregion

#region Сутності (Entities)

public abstract class BaseEntity
{
    public int Id { get; set; }
}

public class Category : BaseEntity
{
    [Required]
    public string Name { get; set; } = string.Empty;

    public int? ParentCategoryId { get; set; }
    public Category? ParentCategory { get; set; }

    public ICollection<Category> SubCategories { get; set; } = new List<Category>();
    public ICollection<Product> Products { get; set; } = new List<Product>();
}

public class Product : BaseEntity
{
    [Required]
    public string Name { get; set; } = string.Empty;

    [Range(0.01, 100000.00)]
    public decimal Price { get; set; }

    public string[] Tags { get; set; } = Array.Empty<string>();

    public byte[]? ProductImageData { get; set; }

    public int CategoryId { get; set; }
    public Category Category { get; set; } = null!;

    public ICollection<OrderItem> OrderItems { get; set; } = new List<OrderItem>();
}

public class Customer : BaseEntity
{
    [Required]
    public string Email { get; set; } = string.Empty;

    public Address ShippingAddress { get; set; } = new Address();

    public ICollection<Order> Orders { get; set; } = new List<Order>();
}

public class Order : BaseEntity
{
    public DateTime OrderDate { get; set; }
    public OrderStatus Status { get; set; }

    public int CustomerId { get; set; }
    public Customer Customer { get; set; } = null!;

    public ICollection<OrderItem> OrderItems { get; set; } = new List<OrderItem>();
}

public class OrderItem : BaseEntity
{
    [Range(1, 100)]
    public int Quantity { get; set; }

    public int OrderId { get; set; }
    public Order Order { get; set; } = null!;

    public int ProductId { get; set; }
    public Product Product { get; set; } = null!;
}

#endregion

#region Контекст Бази Даних (DbContext)

public class AppDbContext : DbContext
{
    public DbSet<Category> Categories => Set<Category>();
    public DbSet<Product> Products => Set<Product>();
    public DbSet<Customer> Customers => Set<Customer>();
    public DbSet<Order> Orders => Set<Order>();
    public DbSet<OrderItem> OrderItems => Set<OrderItem>();

    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
    {
        // Використовуємо локальний файл SQLite бази даних app.db
        optionsBuilder.UseSqlite("Data Source=app.db");
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // Обмеження унікальності з діаграми
        modelBuilder.Entity<Product>()
            .HasIndex(p => p.Name)
            .IsUnique();

        modelBuilder.Entity<Customer>()
            .HasIndex(c => c.Email)
            .IsUnique();

        // Зв'язок рекурсивної категорії (ParentCategory)
        modelBuilder.Entity<Category>()
            .HasOne(c => c.ParentCategory)
            .WithMany(c => c.SubCategories)
            .HasForeignKey(c => c.ParentCategoryId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}

#endregion

#region Головна програма

public class Program
{
    public static void Main(string[] args)
    {
        using var db = new AppDbContext();

        // Створюємо базу даних, якщо вона ще не існує
        db.Database.EnsureCreated();

        Console.WriteLine("Перевірка та заповнення бази даних...");

        if (!db.Categories.Any())
        {
            // 1. Створення категорій (мінімум 2 об'єкти)
            var electronics = new Category { Name = "Електроніка" };
            var laptops = new Category { Name = "Ноутбуки", ParentCategory = electronics };
            var phones = new Category { Name = "Смартфони", ParentCategory = electronics };

            db.Categories.AddRange(electronics, laptops, phones);
            db.SaveChanges();

            // 2. Створення продуктів (мінімум 2 об'єкти)
            var prod1 = new Product
            {
                Name = "MacBook Pro 16",
                Price = 99999.99m,
                Tags = new[] { "Apple", "Laptop", "M3" },
                Category = laptops
            };

            var prod2 = new Product
            {
                Name = "Samsung Galaxy S24",
                Price = 45000.00m,
                Tags = new[] { "Samsung", "Phone", "Android" },
                Category = phones
            };

            db.Products.AddRange(prod1, prod2);

            // 3. Створення клієнтів (мінімум 2 об'єкти)
            var cust1 = new Customer
            {
                Email = "vladyslava@example.com",
                ShippingAddress = new Address { City = "Київ", Street = "вул. Хрещатик, 1" }
            };

            var cust2 = new Customer
            {
                Email = "alex@example.com",
                ShippingAddress = new Address { City = "Львів", Street = "просп. Свободи, 10" }
            };

            db.Customers.AddRange(cust1, cust2);
            db.SaveChanges();

            // 4. Створення замовлень (мінімум 2 об'єкти)
            var order1 = new Order
            {
                Customer = cust1,
                OrderDate = DateTime.UtcNow.AddDays(-2),
                Status = OrderStatus.Processing
            };

            var order2 = new Order
            {
                Customer = cust2,
                OrderDate = DateTime.UtcNow,
                Status = OrderStatus.Pending
            };

            db.Orders.AddRange(order1, order2);
            db.SaveChanges();

            // 5. Створення елементів замовлення OrderItem (мінімум 2 об'єкти)
            var item1 = new OrderItem
            {
                Order = order1,
                Product = prod1,
                Quantity = 1
            };

            var item2 = new OrderItem
            {
                Order = order2,
                Product = prod2,
                Quantity = 2
            };

            db.OrderItems.AddRange(item1, item2);
            db.SaveChanges();

            Console.WriteLine("Дані успішно створені та збережені у базу даних!");
        }

        // Виведення збережених даних для перевірки
        Console.WriteLine("\n--- Збережені об'єкти у БД ---");
        var orders = db.Orders
            .Include(o => o.Customer)
            .Include(o => o.OrderItems)
                .ThenInclude(oi => oi.Product)
            .ToList();

        foreach (var o in orders)
        {
            Console.WriteLine($"Замовлення №{o.Id} від {o.Customer.Email} | Статус: {o.Status} | Дата: {o.OrderDate:d}");
            foreach (var item in o.OrderItems)
            {
                Console.WriteLine($"  - Товар: {item.Product.Name}, Кількість: {item.Quantity}, Ціна: {item.Product.Price} грн");
            }
        }
    }
}

#endregion