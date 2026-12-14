package main

import (
	"fmt"
)

type Weekday int

const (
	Sunday Weekday = iota
	// iota is a counter from 0
	Monday
	Tuesday
	Wednesday
	Thursday
	Friday
	Saturday
)

func TestFunction() {
	const Pi float64 = 3.14159
	const (
		StatusOk       int = 200
		StatusNotFound int = 404
	)
	// compiletime constant
	c := 3
	// short assignment, only exists in function
	fmt.Println(c)

	var (
		x int    = 1000
		s string = "pair assignment"
	)
	// go always has a "zero value" for different types
	// number -> 0, bool -> false, string -> "", pointer etc. -> nil
	// there is no `undefined`
	fmt.Println("[TestFunction]")
	fmt.Println("x = ", x)
	fmt.Println("s = ", s)
	fmt.Println("consant Pi = ", Pi)
	fmt.Println("constant StatusOk = ", StatusOk)
	fmt.Println("constant StatusNotFound = ", StatusNotFound)
}

func TestString() {
	fmt.Println("[TestString]")
	s := "hello🦀"
	fmt.Println("s = ", s)
	fmt.Println("len(s) = ", len(s))                 // 9. 🦀 is 4 bytes, corresponding to 4 characters
	fmt.Println("len([]rune(s)) = ", len([]rune(s))) // 5

	for i, r := range s {
		// the type of 'r' is rune
		fmt.Println(i, ":", string(r))
	}

	for i := range len(s) {
		fmt.Println(i, ":", string(s[i]))
		// it will print the part of 🦀
	}
}

func main() {
	var a int = 1 // explicit type
	var b = 2     // inferred type
	fmt.Println("a = ", a)
	fmt.Println("b = ", b)
	fmt.Println("Enumeration value of Saturday is ", Saturday)
	TestFunction()
	TestString()
}
