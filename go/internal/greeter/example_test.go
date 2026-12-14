// Examples are runnable documentation: `go test ./...` runs them and checks
// their expected output.
package greeter_test

import (
	"fmt"

	"playground/internal/greeter"
)

func ExampleGreeter_Greet() {
	g := greeter.New("example")
	fmt.Println(g.Greet("go"))
	// Output: hello, go! (from example)
}
