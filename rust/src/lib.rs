//! A tiny example library used by `main.rs` and the tests.

/// Formats greetings.
#[derive(Debug, Clone)]
pub struct Greeter {
    name: String,
}

impl Greeter {
    /// Returns a [`Greeter`] that signs its messages with `name`.
    pub fn new(name: impl Into<String>) -> Self {
        Self { name: name.into() }
    }

    /// Returns a greeting for `who`.
    pub fn greet(&self, who: &str) -> String {
        format!("hello, {who}! (from {})", self.name)
    }
}

/// Reports how many values it was given.
pub fn count<T>(_values: &[T]) -> usize {
    _values.len()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn greet_signs_the_message() {
        let g = Greeter::new("tests");
        assert_eq!(g.greet("world"), "hello, world! (from tests)");
    }

    #[test]
    fn count_reports_the_number_of_values() {
        assert_eq!(count(&[1, 2, 3]), 3);
    }
}
