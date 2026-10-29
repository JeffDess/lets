{ mkTask, ... }:
{
  one = mkTask {
    description = "from a file";
    run = "true";
  };
}
