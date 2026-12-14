package greeter

import "testing"

func TestGreet(t *testing.T) {
	g := New("tests")
	if got, want := g.Greet("world"), "hello, world! (from tests)"; got != want {
		t.Fatalf("Greet() = %q, want %q", got, want)
	}
}

func TestCount(t *testing.T) {
	if got, want := Count(1, 2.0, "three"), 3; got != want {
		t.Fatalf("Count() = %d, want %d", got, want)
	}
}
