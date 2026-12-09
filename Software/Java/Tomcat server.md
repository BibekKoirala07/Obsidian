**Apache Tomcat is a web server and Java Servlet container that allows Java web applications to receive and respond to HTTP requests.**

Imagine you are developing a Spring Boot application with an API:

```
@RestController
public class HelloController {

    @GetMapping("/hello")
    public String hello() {
        return "Hello World";
    }
}
```

When you open:

`http://localhost:8080/hello`

You receive:

```
Hello World
```

But how does your Java method know that someone accessed `/hello`?

**This is where Tomcat comes in.**

Tomcat receives the incoming HTTP request and passes it into your Spring Boot application's request-handling system.

Spring then identifies the appropriate controller method and executes it.

The important distinction is:

- **Tomcat** handles the HTTP connection and Servlet infrastructure.
    
- **Spring MVC** decides which controller should handle the request.
    
- **Your controller** performs the application-specific work.

# **2. Web server vs application server vs Servlet container**

These terms can be confusing when you're starting Spring Boot.

|Component|Main responsibility|
|---|---|
|Web server|Receives HTTP requests and returns HTTP responses, including static content|
|Servlet container|Runs Java Servlets and manages their lifecycle and request handling|
|Application server|Provides a broader set of enterprise application services|
|Tomcat|Combines HTTP server functionality with a Servlet container|

Tomcat is not a full Jakarta EE application server. It mainly implements the Servlet-related web specifications.

**Tomcat provides the environment where Spring MVC's DispatcherServlet can operate.**

# **3. What is a Servlet? (Very important)**

A Servlet is a Java component that receives and processes HTTP requests within a Servlet container.

Before frameworks like Spring MVC became popular, developers often wrote Servlets directly.

For example:

```
@WebServlet("/hello")
public class HelloServlet extends HttpServlet {

    @Override
    protected void doGet(
        HttpServletRequest request,
        HttpServletResponse response
    ) throws IOException {

        response.getWriter().write("Hello World");
    }
}
```

Here:

- `HttpServlet` is the parent class.
    
- `doGet()` processes GET requests.
    
- `HttpServletRequest` represents the incoming request.
    
- `HttpServletResponse` represents the outgoing response.
    

In a traditional Servlet application, Tomcat invokes the appropriate Servlet.

In Spring Boot, you normally don't write these Servlets yourself. Instead, you write:

In Spring Boot, you normally don't write these Servlets yourself. Instead, you write:

```
@RestController
public class HelloController {

    @GetMapping("/hello")
    public String hello() {
        return "Hello World";
    }
}
```

Spring MVC handles much of the low-level Servlet work.

**Key concept:** Spring MVC is built on top of the Servlet API, and its central `DispatcherServlet` is itself a Servlet.

# **4. What is DispatcherServlet?**

This is one of the most important concepts for understanding Spring Boot's HTTP request handling.

`DispatcherServlet` is Spring MVC's **Front Controller**.

A Front Controller is a central component that receives incoming requests and coordinates their processing.

Consider:

```
@GetMapping("/users")
public List<User> getUsers() {
    return userService.getAllUsers();
}
```

When a request arrives at `/users`:

1. Tomcat receives the request.
    
2. Tomcat sends it through the Servlet processing pipeline.
    
3. The `DispatcherServlet` receives it.
    
4. Spring MVC identifies the method with `@GetMapping("/users")`.
    
5. Your controller executes.
    
6. The return value is converted to JSON (typically by Jackson).
    
7. Tomcat writes the HTTP response to the client.
    

This also explains why you can build REST APIs without manually writing HTTP response bytes.

# **5. Embedded Tomcat in Spring Boot**

This is probably the most practical thing to understand.

Traditionally, Java web applications were packaged as WAR files and deployed into an externally installed Tomcat server.

Spring Boot made the common workflow much simpler by supporting an **embedded web server**.

Traditional deployment

External Tomcat

WAR application

Install Tomcat separately and deploy the application into it.

Spring Boot deployment

Executable JAR

Spring Boot app

Embedded Tomcat

Run the application as a Java program with its web server included.

In a typical Spring Boot MVC project, the following starter supplies what you need:

```
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

For typical Spring Boot versions where this starter uses embedded Tomcat by default, you can start the whole application using:

```
mvn spring-boot:run
```

Or run your packaged executable JAR:

```
java -jar myapp.jar
```

You don't have to install a separate Tomcat instance.

**Important:** Embedded Tomcat is still real Tomcat. It simply runs inside your Spring Boot application's process.

# **6. Ports and localhost**

Tomcat needs a network port to accept HTTP requests.

For a typical Spring Boot application, the default is **8080**.

For example:

`http://localhost:8080/api/users`

Here's what each part means:

|Part|Meaning|
|---|---|
|`http`|Communication protocol|
|`localhost`|Your own computer|
|`8080`|Network port the server listens on|
|`/api/users`|Request path handled by your application|

You can change the port in `application.properties`:

```
server.port=9090
```

Or in `application.yml`:

```
server:
  port: 9090
```

Now your API becomes accessible at:

`http://localhost:9090/api/users`

A common beginner issue is seeing:

```
Port 8080 was already in use
```

This means another process is using the same port.

On Linux, check it using:

```
sudo lsof -i :8080
```

You can stop the process using that port or configure your Spring Boot application to use another port.

# **7. What happens when you start Spring Boot?**

Suppose your main class is:

```
@SpringBootApplication
public class DemoApplication {

    public static void main(String[] args) {
        SpringApplication.run(
            DemoApplication.class,
            args
        );
    }
}
```

When you run this class, Spring Boot typically performs these steps:

1. Creates and initializes the Spring application context.
    
2. Scans for Spring-managed components such as controllers and services, and applies auto-configuration.
    
3. Creates the embedded Servlet web server (Tomcat in a typical MVC application).
    
4. Registers the DispatcherServlet and other necessary web components.
    
5. Starts Tomcat and begins listening for HTTP requests.
    

You will usually see a startup log similar to:

```
Tomcat started on port 8080 (http)
Started DemoApplication
```

This means your application has started and the HTTP server is listening.

It doesn't automatically mean every endpoint, database connection, or third-party integration is healthy.

# **8. Tomcat threads and concurrent requests**

This becomes important when you start building APIs that multiple users access.

Imagine three users send API requests simultaneously.

User A

User B

User C

**Tomcat**

Thread 1

Thread 2

Thread 3

**Spring controllers and services**

In the traditional Spring MVC request model, Tomcat uses request-processing threads to handle concurrent requests.

This means:

- Multiple requests can execute your controller code concurrently.
    
- A slow or blocking operation can occupy a request thread.
    
- A shared mutable variable can cause concurrency bugs.
    
- Blocking database calls and external API calls can affect the number of requests your application handles efficiently.
    

For example, this controller is dangerous:

```
@RestController
public class CounterController {

    private int count = 0;

    @GetMapping("/count")
    public int count() {
        return ++count;
    }
}
```

Why?

By default, a Spring controller is a singleton bean. Multiple request threads may access `count` simultaneously.

The `++count` operation is not atomic, so increments can be lost.

A simple thread-safe alternative is:

```
private final AtomicInteger count = new AtomicInteger();

@GetMapping("/count")
public int count() {
    return count.incrementAndGet();
}
```

You don't need advanced multithreading knowledge immediately, but remember that controllers can serve multiple users concurrently.

# **9. HTTP methods, status codes, and Tomcat**

When learning Spring Boot, you will use HTTP constantly.

|HTTP method|Typical usage|Spring annotation|
|---|---|---|
|GET|Retrieve data|`@GetMapping`|
|POST|Create data|`@PostMapping`|
|PUT|Replace/update data|`@PutMapping`|
|PATCH|Partially update data|`@PatchMapping`|
|DELETE|Delete data|`@DeleteMapping`|

Also learn these common HTTP status codes:

|Status|Meaning|
|---|---|
|200|OK|
|201|Created|
|400|Bad Request|
|401|Unauthorized (authentication required or failed)|
|403|Forbidden|
|404|Not Found|
|405|Method Not Allowed|
|500|Internal Server Error|
|503|Service Unavailable|

Tomcat handles the HTTP protocol and response delivery, while Spring MVC and your application usually determine the status code and response body for API requests.

For example:

```
@PostMapping("/users")
public ResponseEntity<String> createUser() {
    return ResponseEntity
        .status(HttpStatus.CREATED)
        .body("User created");
}
```

This produces a `201 Created` response.

# **10. Filters and interceptors**

As you progress with Spring Boot, you will encounter authentication, logging, CORS, and security.

Two key concepts are **Servlet Filters** and **Spring MVC Interceptors**.

HTTP Request

Tomcat

HTTP / Servlet infrastructure

Servlet Filters

Logging, security, CORS and other processing

DispatcherServlet

Spring MVC request handling

Spring MVC Interceptors

Pre- and post-handler processing

Controller

Business endpoint

A Servlet Filter can act before a request reaches the `DispatcherServlet`, and it can also process the response.

Spring MVC Interceptors operate within the Spring MVC processing flow.

For now, understand the difference. Later, when learning Spring Security, you'll see why filter chains are important.

# **11. Tomcat vs Spring Boot vs Spring MVC**

This is the distinction you should memorize.

|Technology|Responsibility|
|---|---|
|Java|Programming language and runtime|
|Tomcat|HTTP server and Servlet container|
|Spring Framework|Dependency injection, bean management, and application infrastructure|
|Spring MVC|Servlet-based web framework that maps HTTP requests to controllers|
|Spring Boot|Simplifies configuration, dependency management, and application startup|

Think of it this way:

**Spring Boot starts the application. Tomcat receives HTTP requests. Spring MVC routes them. Your application code handles the business logic.**

Also, Tomcat is not mandatory for every Spring Boot application. Spring Boot supports other embedded servers, and reactive applications may use Reactor Netty instead.

# **12. Things you don't need to learn yet**

When you're just starting Spring Boot, you can leave the following topics for later:

- Installing and configuring standalone Tomcat.
    
- Detailed `server.xml` configuration.
    
- Deploying WAR files into an external Tomcat.
    
- Tomcat clustering and session replication.
    
- Advanced thread-pool tuning.
    
- SSL connector configuration and production server tuning.
    

These are useful in production environments, but they're not prerequisites for building your first Spring Boot APIs.

# **13. Test your understanding**

**Quick knowledge check**

0 of 4 answered

1. Which component receives an HTTP request on port 8080 in a typical Spring Boot MVC application?

Spring Data JPA

Embedded Tomcat

The database

2. What does DispatcherServlet do?

Manages database tables

Compiles Java source code

Coordinates Spring MVC request handling

3. Do you normally need to install external Tomcat for a Spring Boot executable JAR?

No

Yes

4. Why can a mutable field in a controller be dangerous?

Controllers cannot contain fields

Multiple requests may access it concurrently

Tomcat deletes it after every request

Check answersReset

# **14. What you should learn next**

Once you've understood Tomcat, this is the most effective sequence for continuing with Spring Boot:

1

**Spring Boot project structure**

Understand main(), @SpringBootApplication, dependencies, and configuration.

2

**Dependency Injection and Beans**

Learn @Component, @Service, @Repository, and constructor injection.

3

**REST Controllers**

Learn @RestController, @GetMapping, @PostMapping, @RequestBody, and @PathVariable.

4

**Spring MVC request lifecycle**

Explore DispatcherServlet, request mapping, JSON conversion, and exception handling.

5

**Spring Data JPA**

Learn entities, repositories, and database integration.

6

**Validation and exception handling**

Understand @Valid, validation errors, and @ControllerAdvice.

7

**Spring Security**

Learn authentication, authorization, security filters, and JWT.

## **Final takeaway**

If you remember only five things about Tomcat while learning Spring Boot, remember these:

1. Tomcat is an HTTP server and Servlet container.
    
2. Spring Boot commonly includes embedded Tomcat, so you don't need to install it separately.
    
3. Tomcat receives the request; Spring MVC's `DispatcherServlet` coordinates routing it to your controller.
    
4. Tomcat uses threads to process concurrent requests in a traditional Spring MVC application.
    
5. Tomcat is the server infrastructure, not the place where you write your business logic.
    

**Your next practical exercise:** Create a small Spring Boot project with one `@RestController`, run it, and send a GET request using Postman. Watch the Tomcat startup logs and trace how the request reaches your controller. That single exercise will make most of these concepts much easier to understand.

Since you already understand backend development, the best way to learn Spring and Spring Boot is **not to start with controllers, annotations, HTTP methods, or CRUD operations.**

You should first understand **how Spring thinks, how it manages an application, and what happens behind the scenes.**

The biggest difference between Spring and many other backend frameworks is that Spring is not just a collection of libraries. It is an **application management system** that controls how objects are created, connected, configured, initialized, and destroyed.

Here are the concepts I would focus on, in order of importance.

# **1. Inversion of Control (IoC) — the foundation of Spring**

This is probably the single most important concept to understand.

In ordinary Java, you control object creation.

```
class OrderController {
    OrderService service = new OrderService();
}
```

Your controller decides when and how to create `OrderService`.

But imagine your service also needs a repository:

```
class OrderService {
    OrderRepository repository = new OrderRepository();
}
```

And your repository needs a database connection.

Now different classes are responsible for constructing their own dependencies. This can make configuration, testing, and changing implementations difficult.

Spring approaches this differently.

Without IoC container

Controller

Creates Service

Creates Repository

Objects construct their dependencies.

With Spring IoC

Spring Container

Creates objects

Connects dependencies

Spring creates and assembles managed objects.

This is **Inversion of Control**: you give the framework responsibility for managing certain parts of your application instead of doing everything manually.

In Spring, the component responsible for this is called the **IoC container**.

Once you understand IoC, many Spring features stop feeling mysterious.

# **2. Dependency Injection (DI) — how Spring connects objects**

IoC is the broader principle. Dependency Injection is one of the main ways Spring implements it.

Consider:

```
@Service
public class OrderService {

    private final OrderRepository repository;

    public OrderService(OrderRepository repository) {
        this.repository = repository;
    }
}
```

There is no `new OrderRepository()` here.

Spring determines which repository object is required and provides it when constructing the service.

Conceptually, Spring performs something similar to:

```
OrderRepository repository = new OrderRepository();
OrderService service = new OrderService(repository);
```

But the Spring container manages that process.

This has major benefits:

- Implementations can be replaced without rewriting their consumers.
    
- Dependencies are explicit.
    
- Unit tests can provide fake or mocked dependencies.
08:45 AM	06:00 PM	09:15	09    
- Configuration and object lifecycle are centralized.
    

**The key mental model:** Your application declares what it needs. Spring determines how to supply it.

# **3. Beans and ApplicationContext — the object management system**

You will constantly hear the term **Bean**.

A Bean is simply an object managed by Spring's IoC container.

Not every Java object is a Bean.

For example:

```
User user = new User();
```

This is an ordinary Java object, unless Spring itself manages its creation through some configuration.

A service discovered through Spring component scanning, however, can become a managed Bean.

The `ApplicationContext` is the primary Spring container interface that provides access to these managed objects and other application services.

Think of the container as a registry that also knows how to create and connect objects.

**Spring ApplicationContext**

OrderService bean

UserService bean

OrderRepository bean

DataSource bean

The container manages bean creation, dependency resolution, scopes, and lifecycle.

## **One important detail: Bean scope**

By default, Spring Beans are **singleton scoped**.

That means one Bean instance per Spring container and Bean definition, not one new object per request.

This has a major implication for backend developers.

If a service stores request-specific data in a mutable field, concurrent requests can interfere with each other.

Therefore, most services should be designed as stateless components.

# **4. Spring Framework vs Spring Boot — understand the boundary**

Many beginners treat Spring and Spring Boot as the same thing.

They are related, but they have different responsibilities.

|Spring Framework|Spring Boot|
|---|---|
|Provides the IoC container|Simplifies application setup|
|Implements dependency injection|Provides auto-configuration|
|Provides Spring MVC|Provides convenient web starters|
|Supports transactions|Integrates configuration conventions|
|Provides core infrastructure|Simplifies packaging and startup|

Spring Boot is built on top of Spring Framework.

A useful analogy:

**Spring Framework provides the machinery. Spring Boot provides a practical way to assemble and start that machinery with less manual configuration.**

If you understand what Spring Framework is doing, Spring Boot becomes much easier to debug.

# **5. Auto-configuration — why Spring Boot feels magical**

Suppose your application includes:

- Spring MVC
    
- A database driver
    
- Spring Data JPA
    

Spring Boot inspects the dependencies, configuration properties, and existing Beans.

Based on those conditions, it can automatically configure components such as:

- An embedded web server.
    
- A DataSource.
    
- Transaction infrastructure.
    
- JSON serialization support.
    
- Spring MVC infrastructure.
    

But this is not random magic.

Spring Boot's auto-configuration is based on **conditions**.

For example, a configuration may apply only when a particular library is on the classpath and a particular Bean has not already been defined.

This leads to one of the most useful Spring debugging questions:

**"Was this Bean created by my code, component scanning, or auto-configuration?"**

When something unexpectedly exists or doesn't exist, that question is often more useful than examining the controller.

# **6. Classpath and dependency management**

If you come from Node.js, Python, Go, or .NET, you probably already understand packages and dependencies.

In Java, however, the **classpath** is especially important.

The classpath tells the JVM where to locate classes and libraries.

Spring Boot uses the presence or absence of certain libraries to influence auto-configuration.

For example:

```
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

Adding this starter doesn't merely make JPA classes available. It can also trigger Spring Boot configuration for JPA-related infrastructure.

Understand the relationship:

Dependencies on classpath

Auto-configuration conditions evaluated

Beans and infrastructure configured

Also learn Maven or Gradle well enough to understand dependency resolution, transitive dependencies, version compatibility, and build lifecycles.

These are foundational rather than Spring-specific concerns.

# **7. Proxies and AOP — the hidden mechanism behind many Spring features**

This is one of the most valuable concepts to learn early.

Spring often wraps your objects in **proxies**.

A proxy is another object that sits between the caller and the target object and can add behavior around method execution.

For example, consider:

```
@Transactional
public void transferMoney() {
    // debit one account
    // credit another account
}
```

You didn't manually write:

```
beginTransaction();
try {
    transferMoney();
    commitTransaction();
} catch (Exception e) {
    rollbackTransaction();
    throw e;
}
```

So how does Spring manage the transaction?

In common Spring configurations, a proxy intercepts calls to transactional methods and manages the transaction around them.

Caller

Calls the service

Spring Proxy

Applies transaction advice

Target Service

Runs business logic

Spring Proxy

Commits or rolls back when required

This introduces **Aspect-Oriented Programming (AOP)**.

You don't need to master AOP immediately, but understanding proxies explains behavior that would otherwise seem confusing.

For example, a method calling another method on the same object can bypass proxy-based transaction interception. This is the well-known _self-invocation problem_.

This knowledge becomes useful for transactions, caching, asynchronous execution, and method security.

# **8. Transactions — understand their boundaries**

You may already know database transactions from other backend technologies.

What is different in Spring is how transaction boundaries are commonly managed through application infrastructure.

Instead of manually opening and closing a transaction, you often declare a boundary using `@Transactional`.

But you should understand the underlying principles:

- Transactions have a beginning and end.
    
- They operate against transactional resources, commonly databases.
    
- A transaction can commit or roll back.
    
- Isolation levels affect concurrent operations.
    
- Nested method calls do not necessarily create independent transactions.
    
- By default, Spring rolls back on unchecked exceptions and `Error`, but not all checked exceptions.
    

Also, a database transaction does **not** automatically make an external HTTP request or message queue operation atomic.

For example, charging a payment provider and updating a database cannot safely be treated as one ordinary database transaction.

Understanding these boundaries is essential for real backend systems.

# **9. The application lifecycle and configuration**

A Spring application has a lifecycle.

It is not simply `main()` followed by endlessly listening for requests.

A simplified view:

1. Spring Boot reads the application configuration and prepares the environment.
    
2. The ApplicationContext is created.
    
3. Bean definitions are discovered or registered.
    
4. Dependencies are resolved and non-lazy singleton Beans are generally instantiated.
    
5. Initialization callbacks and lifecycle processing take place.
    
6. The application completes startup and becomes ready to handle work.
    
7. During shutdown, Spring closes the context and performs relevant cleanup.
    

Understanding this lifecycle helps explain:

- Why certain errors happen at startup rather than on the first request.
    
- Why circular dependencies can prevent the application from starting.
    
- Why some resources must be closed during shutdown.
    
- Why constructor injection is generally preferred.
    
- Why executing complex business logic during Bean construction can be problematic.
    

You should also understand configuration precedence and externalized configuration.

For instance, a database URL may come from a configuration file, an environment variable, or a command-line argument. Knowing which source wins is important when debugging deployment issues.

# **10. Persistence context and ORM — don't confuse Java objects with database rows**

When working with Spring Data JPA and Hibernate, an important conceptual shift is understanding the **persistence context**.

An ORM does not simply translate every repository method into one obvious SQL statement.

It also manages entity states, identity, change tracking, and synchronization with the database.

For example:

```
@Transactional
public void renameUser(Long id) {
    User user = entityManager.find(User.class, id);
    user.setName("Alex");
}
```

The entity may be updated in the database even though you didn't explicitly call `save()`.

Why?

Because a managed entity can be tracked by Hibernate, and changes may be synchronized to the database when the persistence context is flushed.

This behavior is called **dirty checking**.

Learn these concepts before diving deeply into Spring Data JPA:

- Managed vs detached entities.
    
- Persistence context.
    
- Dirty checking.
    
- Flush vs commit.
    
- Lazy loading.
    
- N+1 query problems.
    
- Transaction boundaries.
    

A repository abstraction doesn't eliminate the need to understand SQL and database behavior.

# **11. Exceptions, request boundaries, and failure propagation**

In backend development, failures occur at different layers.

A request may fail because of:

- Invalid input.
    
- Business rule violations.
    
- Missing data.
    
- Database constraints.
    
- Timeouts.
    
- Infrastructure failures.
    
- Programming errors.
    

Spring provides mechanisms to translate and handle some of these failures, but it is still your responsibility to design clear error boundaries.

A useful distinction is:

**Domain errors** describe expected business outcomes, while **technical errors** describe failures of the system or its dependencies.

For example, "insufficient balance" is a business condition. "Database connection timed out" is an infrastructure failure.

Treating both as an HTTP 500 with the same generic message makes debugging and client integration harder.

# **12. A mental model that connects everything**

Rather than memorizing annotations, understand the entire system as a series of cooperating layers.

**Java / JVM**

Runs bytecode, threads, memory management, and garbage collection

**Spring IoC Container**

Creates Beans, wires dependencies, manages their lifecycle

**Spring Infrastructure**

Web handling, transactions, security, AOP, data access

**Your application**

Business logic, domain models, services, workflows

Spring Boot

Makes it easier to assemble, configure, launch, and operate these parts.

This is a conceptual relationship, not a literal runtime call stack. The JVM supports everything, the Spring container manages the application components, and Spring Boot streamlines their assembly.

## **How I would prioritize your learning**

Given your existing backend knowledge, I'd spend your first few study sessions on the following:

|Priority|Concept|What you should be able to explain|
|---|---|---|
|1|IoC and DI|Who creates an object, and who supplies its dependencies?|
|2|Beans and ApplicationContext|Which objects does Spring manage, and for how long?|
|3|Auto-configuration|Why did Spring Boot create a component automatically?|
|4|JVM and Java fundamentals|How do class loading, exceptions, generics, and concurrency work?|
|5|Proxies and AOP|How does functionality execute around my method without explicit calls?|
|6|Transactions|Where does a transaction begin, commit, or roll back?|
|7|Configuration and lifecycle|How does the application initialize, and where do its settings come from?|
|8|Persistence context|When and why does Hibernate generate SQL?|

## **The most useful habit for learning Spring**

Whenever you encounter a Spring feature, ask yourself four questions:

1. **Who creates this object?** Is it Java code, Spring, or a third-party library?
    
2. **Who manages its lifecycle?** Is it a Spring Bean, and what is its scope?
    
3. **Is there a proxy involved?** Does the framework add behavior before or after method execution?
    
4. **What triggers this behavior?** Is it component scanning, configuration, an annotation, an auto-configuration condition, or an explicit method call?
    

These questions are much more transferable than memorizing `@GetMapping`, `@Autowired`, or `@PathVariable`.

**My recommended starting point is to understand IoC, DI, and the ApplicationContext deeply before exploring the web layer.** Once you understand how Spring constructs and manages your application, most of Spring Boot's behavior becomes easier to reason about, including security, database transactions, background jobs, testing, and configuration.