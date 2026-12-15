main is static because JVM needs to call the entry point without first creating an instance of your class.
Primitive - byte, short int long float double char boolean (in OOP but primitive exists). Java typically caches certain Integer values (commonly `-128` to `127`). Autoboxing may reuse cached objects.
reference - String(StringPool, ), Object, ArrayList, Integer
Always pass by value is java. object p contains reference value. 
Java passes a copy of everything, including object references.
.equals, 
Arrays are objects in Java.
Exceptions(Checked(compiler forces you to handle them) and Unchecked(extends run time exceptions)): Null Pointer, NullPointerException, ClassCastException, IllegalArgumentException,IndexOutOfBoundsException
```
Throwable
├── Error
└── Exception
     ├── RuntimeException
     └── Checked Exceptions
```
Generics(always extends, doesn't work with primitive type) - Helps parametrize types, code reusability and No explicit casting, compile time type checks, Type Inteference, Work on methods also. Bounded Generics, Multiple Bounds(class before interface), Unknown types(Wildcards, can only add null, safe for reading only, extends and super), invariants. PCES, Producer Extends, consumer super, Generics are invariants,, Arrays are Covariant. Backward compability for Generics so compile time type checking. Manual type casting is happening but compiler is doing it. No Generic Exceptions, Cannot Have Static Members Using Class Type Parameter. > Avoid raw types unless you're dealing with legacy code, could be generic constructor also. Generic Interface 
./mvnw spring-boot:run