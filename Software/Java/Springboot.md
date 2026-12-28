## Tomcat Server
Tomcat is the environment in which java code runs on. Tomcat just knows how to work with Servlets only. Spring MVC build its web framework on top of that Servlet infrastructure.

Servlet is the java component that handles request and return response. 
```java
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
This is happening in Spring boot but Spring MVC handles this for us. 

We need to learn about Servlet Container also. 
Servlet Container is the environment responsible for managing Servlets. Tomcat is such a server. 

**Client (Browser / Postman)**

Sends GET /hello

**Tomcat HTTP Server**

Receives HTTP request

**DispatcherServlet**

Spring MVC's front controller

**HelloController**

Finds the matching @GetMapping

**hello()**

Returns a String

**HTTP Response**

A little more detail:

- Tomcat receives the HTTP request.
    
- Spring MVC's `DispatcherServlet` acts as the central request dispatcher.
    
- It finds the appropriate controller method.
    
- Your method executes.
    
- Spring uses an HTTP message converter to convert the returned value into the response body.
    
- Tomcat sends the response back.
    

This is the foundation of Spring MVC.

# **What we'll learn next**

I don't want to rush into JPA and Security without understanding how Spring itself works.

Our progression:

1. **Spring Core:** IoC, Dependency Injection, Beans, ApplicationContext.
    
2. **Spring MVC:** Controllers, HTTP methods, request parameters, path variables, request bodies.
    
3. **DTOs:** How real backend applications structure requests and responses.
    
4. **Service Layer:** Business logic and dependency injection.
    
5. **Spring Data JPA:** Entities, repositories, Hibernate, relationships.
    
6. **PostgreSQL:** Real database integration.
    
7. **Validation and Exception Handling:** Production-quality APIs.
    
8. **Spring Security:** Authentication, authorization, JWT.
    
9. **Testing:** JUnit, Mockito, integration tests.
    
10. **Production:** Docker, environment configuration, deployment.

### Beans
### 
### Spring IOC Container. 

**Spring Boot learning path**

Starting now

1. **Phase 1 — Spring fundamentals**
    
    Controllers, mappings, request parameters, request bodies, responses, IoC, dependency injection, beans.
    
    Current phase
    
2. **Phase 2 — Building proper APIs**
    
    DTOs, validation, exception handling, HTTP status codes, response structures.
    
3. **Phase 3 — Database integration**
    
    PostgreSQL, Spring Data JPA, Hibernate, entities, repositories, relationships, transactions.
    
4. **Phase 4 — Application architecture**
    
    Controller → Service → Repository, interfaces, dependency inversion, application structure.
    
5. **Phase 5 — Security**
    
    Spring Security, authentication, authorization, JWT, password hashing.
    
6. **Phase 6 — Production backend**
    
    Configuration, environment variables, profiles, logging, testing, Docker, deployment.


| Concept              | What you need to understand                  |
| -------------------- | -------------------------------------------- |
| IoC Container        | How Spring manages objects                   |
| Beans                | What objects Spring manages                  |
| Dependency Injection | How dependencies are provided                |
| Component Scanning   | How Spring discovers components              |
| `@Configuration`     | How to define application configuration      |
| `@Bean`              | How to register manually constructed objects |
| Interfaces           | How to design loosely coupled services       |
| Proxies / AOP        | How Spring intercepts method calls           |
| ApplicationContext   | The central Spring container                 |
| Lifecycle            | How beans are created and destroyed          |

One particularly important distinction:

- `@Component` tells Spring a class can be discovered and managed.
    
- `@Service` is a specialized component annotation for service-layer classes.
    
- `@Repository` is a specialized component annotation for persistence-layer classes.
    
- `@Bean` registers an object returned by a method, typically inside a `@Configuration` class.


|Session|Subject|Priority|
|---|---|---|
|1|IoC, Beans, ApplicationContext, DI|Critical|
|2|Interfaces, abstraction, bean selection, `@Qualifier`, `@Primary`|Critical|
|3|`@Configuration`, `@Bean`, component scanning|High|
|4|Spring Boot auto-configuration and starters|Critical|
|5|DTOs, validation, exception handling|Critical|
|6|JPA, Hibernate, entities, repositories|Critical|
|7|Transactions, proxies, AOP|High|
|8|Spring Security and JWT|High|
	|9|Testing and production configuration|High|

**Iterable**

**Collection**

**List**

ArrayList, LinkedList

**Set**

HashSet, TreeSet

**Queue**

PriorityQueue, ArrayDeque

**Map** (separate from Collection)

One important thing: `Map` is part of the Collections Framework, but it does NOT implement the `Collection` interface.

That's an important distinction.



## **Spring Boot learning roadmap**

1. **HTTP and REST API**
    
    - GET, POST, PUT, PATCH, DELETE
        
    - HTTP status codes
        
    - Request body, headers, query parameters
        
    - ResponseEntity
        
    - Idempotency
        
    
2. **Spring Core**
    
    - IoC and Dependency Injection
        
    - ApplicationContext
        
    - Bean lifecycle
        
    - @Component, @Service, @Repository
        
    - Constructor injection
        
    - Bean scopes: Singleton, Prototype
        
    
3. **Request processing**
    
    - DispatcherServlet
        
    - HandlerMapping
        
    - HandlerAdapter
        
    - Argument resolvers
        
    - Message converters
        
    - Jackson serialization/deserialization
        
    
4. **Validation and exception handling**
    
    - @Valid
        
    - @NotNull, @NotBlank, @Size
        
    - BindingResult
        
    - @ExceptionHandler
        
    - @ControllerAdvice
        
    - Custom exceptions
        
    
5. **Database and persistence**
    
    - JDBC
        
    - JPA
        
    - Hibernate
        
    - Entity relationships
        
    - Spring Data JPA
        
    - Transactions and @Transactional
        
    - Lazy vs eager loading
        
    
6. **Spring Security**
    
    - Authentication vs authorization
        
    - SecurityFilterChain
        
    - Filters
        
    - JWT
        
    - Password encoding
        
    - Role-based access control
        
    
7. **Production-level Spring Boot**
    
    - Configuration and profiles
        
    - Logging
        
    - Actuator
        
    - Unit and integration testing
        
    - Docker
        
    - Caching
        
    - Pagination