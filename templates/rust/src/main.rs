fn hello(name: &str) -> String {
    format!("hello {name}")
}

fn main() {
    println!("{}", hello("world"));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn says_hello() {
        assert_eq!(hello("world"), "hello world");
    }
}
