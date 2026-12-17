[Refactoring.Guru: Design Patterns](https://refactoring.guru/design-patterns)
The book _Design Patterns: Elements of Reusable Object-Oriented Software_ describes 23 patterns. Its four authors are known as the Gang of Four (GoF).
GoF patterns are one part of the broader topic of [[Design Patterns]].
## Creational Patterns
Creational patterns help decide **how objects are created**. Instead of making the rest of your code responsible for every detail of construction, they provide ways to manage that work.

For example, imagine creating a report. Your code needs a report, but the exact type or construction steps may vary. A creational pattern can keep those decisions separate from the code that uses the report.
#### Factory Method
It is useful when there are multiple implementation of same functionality
Factory Method defines a method for creating an object, while letting subclasses decide **which concrete type** to create.

A parent class can define work that uses an object without being tied to one particular implementation. Subclasses choose the implementation by overriding the factory method.

For example, a notification service defines the process of sending a notification. Different services choose whether to create an email or SMS notification:

```java
interface Notification {
    void send(String message);
}

class EmailNotification implements Notification {
    public void send(String message) {
        System.out.println("Email: " + message);
    }
}

class SmsNotification implements Notification {
    public void send(String message) {
        System.out.println("SMS: " + message);
    }
}

abstract class NotificationService {
    // Factory method: subclasses decide what to create.
    protected abstract Notification createNotification();

    public void notifyUser(String message) {
        Notification notification = createNotification();
        notification.send(message);
    }
}

class EmailNotificationService extends NotificationService {
    @Override
    protected Notification createNotification() {
        return new EmailNotification();
    }
}

class SmsNotificationService extends NotificationService {
    @Override
    protected Notification createNotification() {
        return new SmsNotification();
    }
}
```

Usage:

```java
NotificationService service = new EmailNotificationService();
service.notifyUser("Your order has shipped.");
```

Here, `notifyUser()` knows it needs a `Notification`, but does not know whether it is email or SMS. The chosen subclass supplies that decision through `createNotification()`.

**Trade-off:** Adding a notification type can require another service subclass. Factory Method helps when varying object creation is useful; it may be unnecessary for simple cases.

#### Abstract Factory

Creates families of related objects.

An abstract factory provides an interface for creating several related products. Choosing one concrete factory keeps those products compatible without client code choosing each concrete class separately.

```java
interface Button { void render(); }
interface Checkbox { void render(); }

class LightButton implements Button {
    public void render() { System.out.println("Light button"); }
}

class LightCheckbox implements Checkbox {
    public void render() { System.out.println("Light checkbox"); }
}

class DarkButton implements Button {
    public void render() { System.out.println("Dark button"); }
}

class DarkCheckbox implements Checkbox {
    public void render() { System.out.println("Dark checkbox"); }
}

interface WidgetFactory {
    Button createButton();
    Checkbox createCheckbox();
}
class LightFactory implements WidgetFactory {
    public Button createButton() { return new LightButton(); }
    public Checkbox createCheckbox() { return new LightCheckbox(); }
}
class DarkFactory implements WidgetFactory {
    public Button createButton() { return new DarkButton(); }
    public Checkbox createCheckbox() { return new DarkCheckbox(); }
}

class Screen {
    void render(WidgetFactory factory) {
        factory.createButton().render();
        factory.createCheckbox().render();
    }
}
// new Screen().render(new DarkFactory());
```

`Screen` works with either family without knowing its concrete widget classes. Unlike Factory Method, the factory groups creation of multiple related product types.

**Trade-off:** Adding a new family is straightforward, but adding a product type requires changing the factory interface and every concrete factory.

#### Builder Pattern

Constructs complex objects step by step. Useful when a constructor would otherwise need many optional parameters.

A builder gives each construction step a name and creates the finished object only when `build()` is called. This makes optional choices easier to read and lets construction validate the final combination.

```java
class Report {
    final String title;
    final boolean includeCharts;

    private Report(Builder builder) {
        title = builder.title;
        includeCharts = builder.includeCharts;
    }

    static class Builder {
        private final String title;
        private boolean includeCharts;

        Builder(String title) { this.title = title; }
        Builder includeCharts(boolean value) {
            includeCharts = value;
            return this;
        }
        Report build() {
            if (title == null || title.isBlank()) {
                throw new IllegalArgumentException("Title is required");
            }
            return new Report(this);
        }
    }
}
// Report report = new Report.Builder("Sales").includeCharts(true).build();
```

**Trade-off:** Named steps make complex construction clearer, but the extra builder is unnecessary for simple objects.

#### Singleton Pattern

Ensures a class has only one instance, with a global point of access to it.

In Java, this guarantee is typically **per class loader**, not necessarily one instance for an entire application or across machines. An enum provides a concise, thread-safe singleton:

```java
enum AppSettings {
    INSTANCE;

    public String environment() { return "production"; }
}
// String environment = AppSettings.INSTANCE.environment();
```

The enum instance is created by the JVM when the enum is initialized. Code can access it without passing an instance around.

**Trade-off:** Global access can hide dependencies, make tests harder to isolate, and introduce shared mutable state. Prefer passing a dependency when a single globally accessible instance is not needed.

#### Prototype Pattern

Creates new objects by copying an existing one.

Copying a configured object can be simpler than rebuilding it when most settings stay the same. Define what a copy means for each field, especially mutable references:

```java
import java.util.ArrayList;
import java.util.List;

class ReportTemplate {
    private final String title;
    private final List<String> sections;

    ReportTemplate(String title, List<String> sections) {
        this.title = title;
        this.sections = new ArrayList<>(sections);
    }
    ReportTemplate copy() {
        return new ReportTemplate(title, sections);
    }
    void addSection(String section) { sections.add(section); }
}
// ReportTemplate original = new ReportTemplate("Sales", List.of("Summary"));
// ReportTemplate copy = original.copy();
// copy.addSection("Details"); // Does not change original's list.
```

The list is copied so each template can change its own sections. Its strings can be shared because they are immutable. A shallow copy of a list containing mutable objects would still share those objects; copy them too if independence is required.

**Trade-off:** Copying preserves existing configuration, but defining correct copies of complex object graphs can be difficult and expensive.

## Structural Patterns

Structural patterns help **combine classes or objects** into larger structures while keeping their responsibilities manageable.

For example, imagine your application expects one payment interface, but a payment provider offers a different one. An Adapter can connect them without requiring the rest of your application to understand the provider's interface.

#### Adapter

Adapter converts one interface into another that client code expects. It is useful when an existing class has the right capability but an incompatible interface.

```java
interface PaymentProcessor {
    void pay(int cents);
}
class PaymentGateway {
    void chargeCents(int amount) { System.out.println("Charged " + amount); }
}
class GatewayAdapter implements PaymentProcessor {
    private final PaymentGateway gateway;
    GatewayAdapter(PaymentGateway gateway) { this.gateway = gateway; }
    public void pay(int cents) { gateway.chargeCents(cents); }
}
// PaymentProcessor processor = new GatewayAdapter(new PaymentGateway());
// processor.pay(500);
```

The client uses `PaymentProcessor`; the adapter translates its call to the gateway's interface.

**Trade-off:** Adapter avoids changing the client or existing class, but adds an indirection and cannot resolve every difference in behavior automatically.

#### Decorator

Decorator wraps an object with the same interface to add behavior. Wrappers can be combined without creating a subclass for every combination.

```java
interface Message {
    String text();
}
class PlainMessage implements Message {
    public String text() { return "Hello"; }
}
class BracketedMessage implements Message {
    private final Message inner;
    BracketedMessage(Message inner) { this.inner = inner; }
    public String text() { return "[" + inner.text() + "]"; }
}
// Message message = new BracketedMessage(new PlainMessage());
// System.out.println(message.text()); // [Hello]
```

Both wrapper and wrapped object implement `Message`, so another decorator can wrap the result.

**Trade-off:** Composition allows flexible combinations, but many wrappers can make behavior and execution order harder to follow.

#### Facade

Facade provides a simpler entry point to a group of subsystem operations. It does not have to prevent callers from using the subsystem directly.

```java
class Inventory {
    void reserve() { System.out.println("Reserved"); }
}
class Shipping {
    void arrange() { System.out.println("Shipping arranged"); }
}
class OrderFacade {
    private final Inventory inventory = new Inventory();
    private final Shipping shipping = new Shipping();
    void placeOrder() {
        inventory.reserve();
        shipping.arrange();
    }
}
// new OrderFacade().placeOrder();
```

The caller uses one operation instead of coordinating both subsystem objects. Real ordering code would also need failure handling and potentially rollback.

**Trade-off:** A facade reduces coupling for common tasks, but can become a large catch-all if too many unrelated responsibilities are added.

#### Proxy

Proxy stands in for another object with the same interface and controls access to it. For example, it can delay expensive creation until the object is needed.

```java
interface Image { void display(); }
class Photo implements Image {
    Photo() { System.out.println("Loading photo"); }
    public void display() { System.out.println("Displaying photo"); }
}
class LazyPhoto implements Image {
    private Photo photo;
    public void display() {
        if (photo == null) photo = new Photo();
        photo.display();
    }
}
// Image image = new LazyPhoto(); // Photo not loaded yet.
// image.display(); // Loads, then displays.
```

The proxy controls when the real object is created. This simple example is not thread-safe; concurrent callers would need synchronization.

**Trade-off:** A proxy can manage access or defer work, but adds complexity and may introduce delays or failures that callers need to understand.

#### Composite

Composite represents individual objects and groups through the same interface, so clients can work with a tree without treating each level differently.

```java
import java.util.ArrayList;
import java.util.List;

interface FileItem { int size(); }
class File implements FileItem {
    private final int bytes;
    File(int bytes) { this.bytes = bytes; }
    public int size() { return bytes; }
}
class Folder implements FileItem {
    private final List<FileItem> children = new ArrayList<>();
    void add(FileItem item) { children.add(item); }
    public int size() {
        int total = 0;
        for (FileItem child : children) total += child.size();
        return total;
    }
}
// Folder folder = new Folder();
// folder.add(new File(100));
// folder.add(new File(200));
// System.out.println(folder.size()); // 300
```

A folder can contain files or other folders. Calling `size()` on a folder delegates to its children recursively.

**Trade-off:** Uniform treatment simplifies tree operations, but common interfaces can obscure differences between leaves and containers. This example also assumes folders do not contain cycles.

#### Bridge

Bridge separates an abstraction from an implementation it uses, so both can vary independently. The abstraction delegates implementation-specific work through an interface.

```java
interface Renderer { void drawCircle(int radius); }
class ScreenRenderer implements Renderer {
    public void drawCircle(int radius) { System.out.println("Screen: " + radius); }
}
class PrintRenderer implements Renderer {
    public void drawCircle(int radius) { System.out.println("Print: " + radius); }
}
abstract class Shape {
    protected final Renderer renderer;
    Shape(Renderer renderer) { this.renderer = renderer; }
    abstract void draw();
}
class Circle extends Shape {
    private final int radius;
    Circle(Renderer renderer, int radius) { super(renderer); this.radius = radius; }
    void draw() { renderer.drawCircle(radius); }
}
// Shape circle = new Circle(new PrintRenderer(), 10);
// circle.draw();
```

New shapes and renderers can be added separately rather than creating a subclass for every shape-renderer combination.

**Trade-off:** Bridge avoids a multiplication of subclasses when both dimensions vary, but adds interfaces and indirection when they do not.

#### Flyweight

Flyweight saves memory by sharing objects that contain common, immutable **intrinsic state**. Context-specific **extrinsic state** stays outside the shared object and is supplied when needed.

```java
import java.util.HashMap;
import java.util.Map;

record TreeType(String name, String color) {
    void draw(int x, int y) {
        System.out.println(name + " " + color + " at " + x + "," + y);
    }
}
class TreeTypes {
    private final Map<TreeType, TreeType> types = new HashMap<>();
    TreeType get(String name, String color) {
        TreeType key = new TreeType(name, color);
        return types.computeIfAbsent(key, ignored -> key);
    }
}
// TreeTypes types = new TreeTypes();
// TreeType oak = types.get("Oak", "Green");
// oak.draw(10, 20);
// types.get("Oak", "Green").draw(30, 40); // Same shared type.
```

Name and color are intrinsic and shared; coordinates are extrinsic and differ per tree. The record contains immutable strings, so sharing its state is safe.

**Trade-off:** Sharing helps when many objects repeat the same state, but lookup and managing external state add complexity. This simple cache is not thread-safe and retains entries for its lifetime.

## Behavioral Patterns

Behavioral patterns help objects **communicate and share responsibilities**. They focus on how objects work together and how behavior can change without putting every decision in one place.

For example, when an order's status changes, several parts of an application may need to know. Observer provides a way to notify interested objects without the order needing to perform all their work itself.

#### Observer

Observer lets an object notify interested observers when its state changes. It is useful when several objects need to react, but the subject should not need to know the details of their work.

```java
import java.util.ArrayList;
import java.util.List;

interface OrderObserver { void updated(String status); }
class Order {
    private final List<OrderObserver> observers = new ArrayList<>();
    void subscribe(OrderObserver observer) { observers.add(observer); }
    void setStatus(String status) {
        for (OrderObserver observer : observers) observer.updated(status);
    }
}
// Order order = new Order();
// order.subscribe(status -> System.out.println("Email: " + status));
// order.subscribe(status -> System.out.println("Log: " + status));
// order.setStatus("Shipped");
```

The order sends the same update to each subscriber without knowing whether it sends email or writes a log. This example passes the status in the notification rather than storing it.

**Trade-off:** Subscribers can be added independently, but notification order, failures, and removing subscriptions may need careful handling. This simple example does not handle those concerns.

#### Strategy

Strategy puts interchangeable ways of performing a task behind one interface. A caller can choose an algorithm without changing the object that uses it.

```java
interface Discount { int apply(int cents); }
class NoDiscount implements Discount {
    public int apply(int cents) { return cents; }
}
class HalfPrice implements Discount {
    public int apply(int cents) { return cents / 2; }
}
class Checkout {
    private final Discount discount;
    Checkout(Discount discount) { this.discount = discount; }
    int total(int cents) { return discount.apply(cents); }
}
// Checkout checkout = new Checkout(new HalfPrice());
// System.out.println(checkout.total(1000)); // 500
```

`Checkout` delegates the calculation to its selected strategy. A different checkout can use `NoDiscount` without changing checkout logic.

**Trade-off:** Algorithms can vary independently, but callers must select a suitable strategy and extra types may be unnecessary for simple rules.

#### Command

Command represents a request as an object. This separates the object requesting an action from the object performing it, allowing requests to be queued, logged, or undone when designed for those purposes.

```java
interface Command { void execute(); }
class Light {
    void turnOn() { System.out.println("Light on"); }
}
class TurnOnLight implements Command {
    private final Light light;
    TurnOnLight(Light light) { this.light = light; }
    public void execute() { light.turnOn(); }
}
class Button {
    private final Command command;
    Button(Command command) { this.command = command; }
    void press() { command.execute(); }
}
// Light light = new Light();
// Button button = new Button(new TurnOnLight(light));
// button.press(); // Light on
```

The button invokes a command without knowing about `Light`. The command holds the receiver and knows which operation to call. Unlike Strategy, which selects how to perform a task, Command packages a request for later invocation; this example does not implement undo.

**Trade-off:** Requests become flexible objects, but each command can add code and undo may require storing additional state.

#### State

State moves behavior that depends on an object's current state into separate state objects. It helps when the same action should behave differently as the object changes state.

```java
interface DoorState { void press(Door door); }
class Closed implements DoorState {
    public void press(Door door) {
        System.out.println("Opening");
        door.setState(new Open());
    }
}
class Open implements DoorState {
    public void press(Door door) {
        System.out.println("Closing");
        door.setState(new Closed());
    }
}
class Door {
    private DoorState state = new Closed();
    void setState(DoorState state) { this.state = state; }
    void press() { state.press(this); }
}
// Door door = new Door();
// door.press(); // Opening
// door.press(); // Closing
```

The door delegates each press to its current state, which also chooses the next state. State and Strategy have similar structures, but State models changing conditions and transitions; Strategy selects an interchangeable algorithm.

**Trade-off:** State-specific behavior stays together, but many states and transitions can introduce many classes and make the overall flow harder to see.

#### Iterator

Iterator provides a way to visit elements one at a time without exposing how a collection stores them. This lets traversal code work with different collection implementations.

```java
import java.util.Iterator;
import java.util.List;

class ReadingList {
    private final List<String> books = List.of("Patterns", "Refactoring");
    Iterator<String> iterator() { return books.iterator(); }
}
// Iterator<String> books = new ReadingList().iterator();
// while (books.hasNext()) System.out.println(books.next());
```

The caller uses `hasNext()` and `next()` rather than accessing the underlying list. Each iterator tracks its own position. Calling `next()` after exhaustion throws `NoSuchElementException`.

**Trade-off:** Traversal is separated from storage, but an iterator adds an object and its behavior during collection changes depends on the implementation.

#### Template Method

Template Method defines the steps of an algorithm in a base class while allowing subclasses to customize specific steps. This keeps the common sequence in one place.

```java
abstract class Report {
    final void generate() {
        System.out.println("Preparing report");
        writeContent();
        System.out.println("Report complete");
    }
    protected abstract void writeContent();
}
class SalesReport extends Report {
    protected void writeContent() { System.out.println("Sales data"); }
}
// new SalesReport().generate();
```

`generate()` fixes the sequence; `SalesReport` supplies the varying step. Unlike Strategy, which delegates to a separate object, Template Method customizes steps through inheritance.

**Trade-off:** Shared flow is easy to reuse, but subclasses are tied to the base class and its fixed sequence may limit flexibility.

#### Chain of Responsibility

Chain of Responsibility passes a request through a sequence of handlers. Each handler can handle it or pass it onward, avoiding a single object that must know every possible handler.

```java
abstract class Handler {
    private Handler next;
    Handler then(Handler next) { this.next = next; return next; }
    final void handle(String request) {
        if (canHandle(request)) process(request);
        else if (next != null) next.handle(request);
        else System.out.println("Unhandled: " + request);
    }
    protected abstract boolean canHandle(String request);
    protected abstract void process(String request);
}
class BillingHandler extends Handler {
    protected boolean canHandle(String request) { return request.equals("billing"); }
    protected void process(String request) { System.out.println("Billing support"); }
}
class TechHandler extends Handler {
    protected boolean canHandle(String request) { return request.equals("technical"); }
    protected void process(String request) { System.out.println("Technical support"); }
}
// Handler first = new BillingHandler();
// first.then(new TechHandler());
// first.handle("technical"); // Technical support
```

Billing declines the request, so it reaches technical support. This chain stops at the first handler that accepts; other designs may let multiple handlers process a request.

**Trade-off:** Handlers can be rearranged independently, but requests may go unhandled and a long chain can be difficult to trace.

#### Mediator

Mediator centralizes communication between objects. Instead of each object knowing and coordinating every other object, they communicate through a mediator that manages their interactions.

```java
interface ChatMediator { void send(String sender, String message); }
class ChatRoom implements ChatMediator {
    public void send(String sender, String message) {
        System.out.println(sender + ": " + message);
    }
}
class User {
    private final String name;
    private final ChatMediator chat;
    User(String name, ChatMediator chat) { this.name = name; this.chat = chat; }
    void send(String message) { chat.send(name, message); }
}
// ChatMediator room = new ChatRoom();
// new User("Ada", room).send("Hello");
```

The user sends through `ChatMediator`, not directly to other users. This minimal room prints the message; a real chat mediator might route it to registered recipients. Unlike Observer's notifications to subscribers, Mediator focuses on coordinating interactions.

**Trade-off:** Objects need fewer direct dependencies, but complicated coordination can make the mediator too large or tightly coupled to participants.

#### Memento

Memento captures an object's state so it can be restored later without exposing its internal representation to the object storing the snapshot. This is useful for undo or checkpoints.

```java
class Editor {
    private String text = "";
    void setText(String text) { this.text = text; }
    String text() { return text; }
    Snapshot save() { return new Snapshot(text); }
    void restore(Snapshot snapshot) { text = snapshot.text; }

    static final class Snapshot {
        private final String text;
        private Snapshot(String text) { this.text = text; }
    }
}
// Editor editor = new Editor();
// editor.setText("First");
// Editor.Snapshot saved = editor.save();
// editor.setText("Second");
// editor.restore(saved);
// System.out.println(editor.text()); // First
```

The caller keeps a snapshot but cannot access its private text. The editor creates and restores it. Because `String` is immutable, this snapshot safely shares the string; mutable state may need copying.

**Trade-off:** Snapshots preserve encapsulation and support restoring state, but frequent or large snapshots can consume significant memory.

#### Interpreter

Interpreter represents expressions in a small language as objects that evaluate themselves. It is useful when a simple grammar has recurring expressions that need interpretation.

```java
interface Expression { int interpret(); }
class NumberExpression implements Expression {
    private final int value;
    NumberExpression(int value) { this.value = value; }
    public int interpret() { return value; }
}
class AddExpression implements Expression {
    private final Expression left, right;
    AddExpression(Expression left, Expression right) {
        this.left = left;
        this.right = right;
    }
    public int interpret() { return left.interpret() + right.interpret(); }
}
// Expression sum = new AddExpression(new NumberExpression(2), new NumberExpression(3));
// System.out.println(sum.interpret()); // 5
```

Each object represents part of an expression tree. Addition asks its child expressions for their values, then combines them. The tree is built manually here; parsing text into expressions is a separate task.

**Trade-off:** Small grammars are easy to represent and extend, but many grammar rules can create many classes and make a dedicated parser more practical.

#### Visitor

Visitor adds operations over a set of object types by placing those operations in separate visitor objects. It helps when the element types stay relatively stable but new operations are added often.

```java
interface Shape { void accept(ShapeVisitor visitor); }
class Circle implements Shape {
    final int radius;
    Circle(int radius) { this.radius = radius; }
    public void accept(ShapeVisitor visitor) { visitor.visit(this); }
}
class Square implements Shape {
    final int side;
    Square(int side) { this.side = side; }
    public void accept(ShapeVisitor visitor) { visitor.visit(this); }
}
interface ShapeVisitor {
    void visit(Circle circle);
    void visit(Square square);
}
class AreaPrinter implements ShapeVisitor {
    public void visit(Circle circle) {
        System.out.println(Math.PI * circle.radius * circle.radius);
    }
    public void visit(Square square) { System.out.println(square.side * square.side); }
}
// Shape shape = new Circle(2);
// shape.accept(new AreaPrinter()); // Approximately 12.57
```

`accept()` calls the visitor overload for the concrete shape. This two-step selection, called **double dispatch**, chooses behavior using both the shape and visitor types. A new visitor can add another operation without changing the shapes.

**Trade-off:** Adding operations is straightforward, but adding a shape requires updating the visitor interface and its implementations. Visitors may also need access to element data.

**Related subjects worth searching for**

- Object-Oriented Programming (OOP) and SOLID principles, which are the foundation the patterns build on
- Software architecture patterns (MVC, microservices, etc.), which are the same idea at a larger scale
- Refactoring, since many patterns are used to clean up messy code
