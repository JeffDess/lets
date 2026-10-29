{
  loadDir,
  mkTask,
  tasks,
  ...
}:
loadDir ./.
// {
  all = mkTask {
    description = "composes a discovered task";
    runtimeInputs = [ tasks.one.app ];
    run = "one";
  };
}
