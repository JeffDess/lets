[
  {
    task = "greet";
    args = [
      "--lastname"
      "Bar"
      "Foo"
    ];
    stdout = "Hello Foo Bar!";
  }
  {
    task = "greet";
    args = [
      "Foo"
      "--lastname"
      "Bar"
    ];
    stdout = "Hello Foo Bar!";
  }
  {
    task = "greet";
    args = [
      "Foo"
      "--lastname=Bar"
    ];
    stdout = "Hello Foo Bar!";
  }
  {
    task = "greet";
    args = [
      "Foo"
      "--uppercase"
    ];
    stdout = "HELLO FOO!";
  }
  {
    task = "greet";
    args = [
      "Foo"
      "-unBar"
    ];
    stdout = "HELLO FOO BAR!";
  }
  {
    task = "greet";
    args = [
      "Foo"
      "-un"
      "Bar"
    ];
    stdout = "HELLO FOO BAR!";
  }
  {
    task = "greet";
    args = [
      "Foo"
      "-u"
      "Baz"
      "-n"
      "Bar"
      "Qux"
    ];
    stdout = "HELLO FOO BAR! (the rest: [Baz][Qux])";
  }
  {
    task = "greet";
    args = [
      "Foo"
      "--watch"
      "-run"
      "-xu"
      "a b"
    ];
    stdout = "Hello Foo! (the rest: [--watch][-run][-xu][a b])";
  }
  {
    task = "greet";
    args = [
      "Foo"
      "--"
      "--lastname"
      "Bar"
    ];
    stdout = "Hello Foo! (the rest: [--lastname][Bar])";
  }
  {
    task = "greet";
    args = [
      "--"
      "Foo"
      "-u"
    ];
    stdout = "Hello Foo! (the rest: [-u])";
  }
  {
    task = "greet";
    args = [
      "Foo"
      "--lastname"
    ];
    status = 1;
    stderr = "--lastname requires a value";
  }
  {
    task = "greet";
    args = [
      "--watch"
      "Foo"
    ];
    status = 1;
    stderr = "unknown option: --watch";
  }
  {
    task = "greet";
    args = [
      "-ux"
      "Foo"
    ];
    status = 1;
    stderr = "unknown option: -x";
  }
  {
    task = "greet_env";
    files."greet.env" = "TOKEN=\${TOKEN:?set TOKEN}\n";
    args = [
      "Foo"
      "--help"
    ];
    stdout = "Usage: greet_env";
  }
  {
    task = "greet_env";
    files."greet.env" = "TOKEN=\${TOKEN:?set TOKEN}\n";
    args = [
      "Foo"
      "--watch"
      "-h"
    ];
    stdout = "Usage: greet_env";
  }
  {
    task = "greet_env";
    files."greet.env" = "TOKEN=\${TOKEN:?set TOKEN}\n";
    args = [
      "Foo"
      "--"
      "--help"
    ];
    status = 1;
    stdout = "";
    stderr = "set TOKEN";
  }
]
