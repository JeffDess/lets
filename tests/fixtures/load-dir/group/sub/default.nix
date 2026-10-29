{ mkTask, ... }:
{
  two = mkTask {
    description = "from a directory";
    run = "true";
  };
}
