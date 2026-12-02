# Tool configuration paths exposed for atom-workspace (FY-0044):
# devShells.flakeyard-shell.passthru.flakeyard.toolConfigs lists .shellcheckrc
# and shellcheckrc (never .editorconfig), and workspace.forbidToolConfigs
# passes on clean and .editorconfig projects while failing on .shellcheckrc and
# shellcheckrc.
{
  facts,
  fixture,
  ...
}:
{
  perSystem =
    { pkgs, system, ... }:
    let
      withForbid =
        name:
        fixture {
          inherit name;
          module.workspace.forbidToolConfigs = true;
        };
      clean = withForbid "good";
      editorconfig = withForbid "editorconfig";
      dotted = withForbid "project-config";
      undotted = withForbid "undotted-config";
      cleanCheck = clean.checks.${system}.workspace-tool-configs;
      editorconfigCheck = editorconfig.checks.${system}.workspace-tool-configs;
      dottedFailure = pkgs.testers.testBuildFailure dotted.checks.${system}.workspace-tool-configs;
      undottedFailure = pkgs.testers.testBuildFailure undotted.checks.${system}.workspace-tool-configs;
      assertions = facts pkgs "test-tool-configs-facts" {
        "toolConfigs lists .shellcheckrc and shellcheckrc" =
          clean.devShells.${system}.flakeyard-shell.passthru.flakeyard.toolConfigs == [
            ".shellcheckrc"
            "shellcheckrc"
          ];
      };
    in
    {
      checks.test-tool-configs = pkgs.runCommand "test-tool-configs" { } ''
        test -e ${assertions}
        test -e ${cleanCheck}
        test -e ${editorconfigCheck}
        dottedLog=${dottedFailure}/testBuildFailure.log
        cat "$dottedLog"
        test "$(grep -cF '  - .shellcheckrc' "$dottedLog")" -eq 1
        undottedLog=${undottedFailure}/testBuildFailure.log
        cat "$undottedLog"
        test "$(grep -cF '  - shellcheckrc' "$undottedLog")" -eq 1
        touch $out
      '';
    };
}
