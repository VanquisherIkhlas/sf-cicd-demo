@isTest
private class HelloServiceTest {
    @isTest
    static void greetReturnsGreeting() {
        String result = HelloService.greet('Ikhlas');
        Assert.areEqual('Hello, Ikhlas', result);
    }
}
