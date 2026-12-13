**OOP** tells you how to structure code using objects, classes, inheritance, etc.
**SOLID** tells you how to design those structures so they don't become a maintenance nightmare.

OOP is building material and SOLID is a architecture principles. 

"Design the application code in such a way that changes remain localized instead of spreading throughout the application"
## S - Single Responsibility
A single class must have only one reason to change. It doesn't means that class must have only one method. It just means that class should be responsible for one particular area of functionality. 

For example
```java
public class Invoice {
	public void calculateTotal() {
		// calculate total. 
	}
	
	public void generatePDF() {
		// generate PDF
	}
}
```
So if we think about it, then there are two entire different functionality here. We can make two different class for it. Each class should have focused responsibility. But class could have 20 methods and still follow SR. Like in `UsersService`, user could register, login, retrieve users and so on. 
## O - Open/Closed
Software entities should be open for extension but closed for modification. 

Basically create a new implementation of an existing contract. 

One thing to remember: OCP doesn't mean you can never modify existing code. It means you should design likely extension points so new requirements don't force unnecessary changes to stable code. 
## L - Liskov Substitution
## I - Interface Segregation
## D - Dependency Inversion