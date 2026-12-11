# SpecSync plugins

Plugins for SpecSync, the tool of Spec Solutions that synchronizes test cases with Azure DevOps and Jira. Each plugin is a separate NuGet package (`SpecSync.Plugin.*`) with its own version and release. **This repository is public**: never add internal URLs, host names, credentials, customer data or other internal details, not even in comments, tests or sample files.

## How plugins relate to SpecSync

- Plugins use SpecSync only through the packages `SpecSync.PluginDependency` and `SpecSync.PluginDependency.CSharpSource` from nuget.org. They do not reference SpecSync source code.
- A plugin version is compatible with all SpecSync versions of the same major version. Raising the version of a `SpecSync.PluginDependency*` package raises the minimum SpecSync version of the plugin: mention it in the release notes ("This version requires SpecSync vX.Y or later").
- Plugins run inside SpecSync on the machines and build servers of SpecSync users. Treat the files they read (test sources, test result files, Excel files, Postman collections) as untrusted input, and do not add network access, telemetry or logging of credentials.

## Layout

- `<plugin folder>/` (e.g. `mstest-test-source-plugin/`): one plugin.
  - `README.md`: the plugin documentation; it is also packed into the NuGet package and shown on nuget.org.
  - `SpecSync.Plugin.<Name>/`: the plugin project.
  - `*.Tests/` (some plugins): the tests of the plugin.
  - `SampleProject/`: a sample that shows how to use the plugin, like a project of a SpecSync user. It does not use the settings of this repository (see its `Directory.Build.props`). Samples can contain failing tests and sample test result files on purpose: do not "fix" them.
  - `<plugin folder>.slnx`: the solution of the plugin.
- `Directory.Build.props`: settings of all projects (language version, NuGet vulnerability audit, security analyzers) and the shared NuGet package settings of the plugins. A plugin project sets only its own package settings: `VersionPrefix`, `Description` and `PackageTags`.
- `build.ps1`: builds, tests and packs the plugins (`Get-Help ./build.ps1 -Detailed`).
- `Resources/`: the package icon.

## Build and test

```
./build.ps1 -Plugin <plugin folder>     # build, test and pack one plugin
./build.ps1                             # all plugins
```

Run the build of every plugin you changed and report the actual results, including test failures. Keep the build free of warnings: fix them instead of suppressing them (no `#pragma warning disable`, `<NoWarn>` or null-forgiving `!` just to silence a warning). If a warning cannot be fixed properly, explain why and ask before suppressing it.

The plugin projects target netstandard2.0: newer C# syntax is fine, but newer .NET APIs are not available.

## Versions and releases

- Every plugin has its own version in `VersionPrefix` of its project. Increase it when you change the plugin, unless it was already increased since the last release of that plugin (check the release tags). Ask which part to increase if it is not clear.
- Release tags: `SpecSync.Plugin.<Name>-v<Version>`. Release notes are on the [GitHub releases page](https://github.com/specsolutions/specsync-plugins/releases).
- A plugin can be provided as source code only, without a NuGet package: set `<IsPackable>false</IsPackable>` in its project and say so at the top of its README. Such plugins are built and tested, but never packed or released.

## Commits

Commit messages are a short summary followed by the SpecSync change number in the form `(SPECSYNC-#NNNN)`. This is the number that also appears in the SpecSync changelog. Ask for it if you do not have it; never guess it. Bug fixes start with `Fix:` and usually name the plugin, e.g. `Fix: SpecSync.Plugin.JestTestSource: async lambda functions are not recognized (SPECSYNC-#1904)`.
