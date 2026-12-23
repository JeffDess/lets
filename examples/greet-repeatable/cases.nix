[
  {
    task = "greet";
    args = [
      "--name"
      "John"
      "--name=Jack"
      "-n"
      "Jeff"
      "-nJane"
    ];
    stdout = "Hello John\nHello Jack\nHello Jeff\nHello Jane";
  }
  {
    task = "greet";
    args = [
      "--name"
      "John Doe"
      "--name"
      "*"
    ];
    stdout = "Hello John Doe\nHello *";
  }
  {
    task = "greet";
    stdout = "";
    stderr = "";
  }
  {
    task = "greet";
    args = [
      "--name"
      "John"
      "--name"
    ];
    status = 1;
    stdout = "";
    stderr = "--name requires a value";
  }
  {
    task = "greet";
    args = [ "--help" ];
    stdout = ''
      Usage: greet [options]
      Options:
        -n, --name <value>   Who to greet  (repeatable)'';
  }
  {
    task = "fallback";
    unset = [ "LETS_GREET_NAME" ];
    stdout = "<Jeff>";
  }
  {
    task = "fallback";
    env.LETS_GREET_NAME = "Foo Bar";
    stdout = "<Foo Bar>";
  }
  {
    task = "fallback";
    args = [
      "--name"
      "John"
      "--name"
      "boss"
    ];
    env.LETS_GREET_NAME = "Foo";
    stdout = "<John>\n<Jeff>";
  }
  {
    task = "fallback";
    args = [ "--name=" ];
    stdout = "<>";
  }
  {
    task = "environment";
    env.LETS_GREET_NAME = "Foo Bar";
    stdout = "1: Foo Bar";
  }
  {
    task = "environment";
    unset = [ "LETS_GREET_NAME" ];
    stdout = "0: ";
  }
  {
    task = "required";
    args = [
      "--name"
      "John"
      "--name"
      "Jack"
    ];
    stdout = "2: John Jack";
  }
  {
    task = "required";
    status = 1;
    stdout = "";
    stderr = "--name is required";
  }
  {
    task = "required";
    args = [
      "--name"
      "John"
      "--name="
    ];
    status = 1;
    stdout = "";
    stderr = "--name is required";
  }
  {
    task = "required";
    args = [ "--help" ];
    stdout = ''
      Usage: required [options]
      Options:
            --name <value>     (required)  (repeatable)'';
  }
  {
    task = "last";
    args = [
      "--name"
      "John"
      "--name"
      "Jack"
    ];
    stdout = "Jack";
  }
]
