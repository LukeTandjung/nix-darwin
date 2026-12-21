{ config, ... }:
{
  # Ordinary module composition: hosts do not select an agents adapter.
  modules.hjem.agents.imports = with config.modules.hjem; [
    agent-tools
    agent-mcp-implementation
    autolith-implementation
    omp-implementation

    agent-mcp
    autolith
    omp
  ];
}
