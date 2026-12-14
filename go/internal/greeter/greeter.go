// Package greeter holds a tiny example used by the demo and its test.
package greeter

import "fmt"

// Greeter formats greetings.
// only uppercase name can be exported
type Greeter struct {
	name string
}

// New returns a Greeter that signs its messages with name.
func New(name string) Greeter {
	return Greeter{name: name}
}

// Greet returns a greeting for who.
func (g Greeter) Greet(who string) string {
	return fmt.Sprintf("hello, %s! (from %s)", who, g.name)
}

// Count reports how many values it was given. The variadic parameter is the
// Go answer to a C++ parameter pack.
func Count(values ...any) int {
	return len(values)
}
