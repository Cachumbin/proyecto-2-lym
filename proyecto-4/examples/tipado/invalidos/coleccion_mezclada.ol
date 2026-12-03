object Par[A, B](val a: A, val b: B)
method main {
  for (x <- new Par(1, "dos")) println(x)
}
