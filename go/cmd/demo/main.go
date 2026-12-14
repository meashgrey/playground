// Package main is the entry point for the Go playground demo.
package main

import (
	"fmt"

	gr "playground/internal/greeter" // name aliase
)

func main() {
	g := gr.New("playground")
	fmt.Println(g.Greet("go"))
	fmt.Println(gr.Count(1, 2.0, "three"))
	fmt.Println(g.Greet("test"))
}
