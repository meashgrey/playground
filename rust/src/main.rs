use playground::{Greeter, count};

fn main() {
    let greeter = Greeter::new("playground");
    println!("{}", greeter.greet("rust"));
    println!("{}", count(&[1, 2, 3]));
}
