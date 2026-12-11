# SpecSync plugins

Each plugin is released separately, with its own version number. A plugin version is compatible with all SpecSync versions of the same major version (e.g. a v5.x plugin works with SpecSync v5); the release notes mention when a plugin requires a later minor version of SpecSync. The release notes of all plugin versions, including the plugins for earlier SpecSync versions, are on the [releases page](https://github.com/specsolutions/specsync-plugins/releases).

In the project that would like to use the plugin, the plugin package ID, version have to be specified in the SpecSync configuration file (`specsync.json`). 
Most of the plugins are published to nuget.org, so SpecSync will automatically load them, but you can 
also specify a custom NuGet package feed or simply a folder where the plugin package (.nupkg) file is stored.

The sample projects in the plugin folders show how to load the plugins from a local folder.

Some plugins can have plugin parameters as well, please check the plugin pages for the details.

```
  "toolSettings": {
    "plugins": [
      {
        "packageId": "SpecSync.Plugin.ExcelTestSource",
        "packageVersion": "5.0.0",
        "parameters": {
          "key1": "value1"
        }
      }
    ] 
  },
```

You can find more information about SpecSync plugins in the [SpecSync documentation](https://speclink.me/specsync-plugins).

Currently the following plugins are available. For more details about the plugin, click on the name.

* [SpecSync.Plugin.ExcelTestResults](excel-test-results-plugin): This plugin can be used to provide test results for Gherkin scenarios from an Excel file. This might 
be useful when manual test executions have to be recorded.
* [SpecSync.Plugin.ExcelTestSource](excel-test-source-plugin): This plugin can be used to synchronize local test cases from an Excel file using the format that Azure DevOps uses when you export Test Cases to CSV.
* [SpecSync.Plugin.MsTestTestSource](mstest-test-source-plugin): Allows synchronizing "C# MsTest Tests" and publish results from TRX result files.
* [SpecSync.Plugin.NUnitTestSource](nunit-test-source-plugin): Allows synchronizing "C# NUnit Tests" and publish results from TRX result files.
* [SpecSync.Plugin.ScenarioOutlinePerExamplesTestCase](scenario-outline-per-exampes-test-case-plugin): This plugin can be used to synchronize scenario outlines with multiple "Examples" blocks to multiple Test Cases (one for each Examples block).
* [SpecSync.Plugin.ScenarioOutlineAsNormalTestCase](scenario-outline-as-normal-test-case-format-plugin): A SpecSync plugin that synchronizes scenario outlines as normal (non-data-driven) Test Cases.
* [SpecSync.Plugin.GenericTestResultMatcher](generic-test-result-matcher-plugin): A SpecSync plugin that can be used to override test result matching rules.
* [SpecSync.Plugin.PostmanTestSource](postman-test-source-plugin): This plugin can be used to synchronize tests from a Postman collection and publish results executed with Newman.
* [SpecSync.Plugin.TestNGTestSource](testng-test-source-plugin): Allows synchronizing "Java TestNG Tests" and publish test result files.
* [SpecSync.Plugin.OnlyPublishTestResults](only-publish-test-results-plugin): This plugin can be used in cases when you would like to publish test results with SpecSync for Test Cases that were not synchronized by SpecSync, but created manually or with other tools.
* [SpecSync.Plugin.JestTestSource](jest-test-source-plugin): Allows synchronizing React/Jest tests from JavaScript, TypeScript, JSX & TSX files and publish results from Jest JSON result files.

## Building the plugins

The plugins need the .NET SDK (10 or later). The `build.ps1` script (PowerShell 7) builds the plugins, runs their tests and creates their NuGet packages in the `artifacts` folder:

```
./build.ps1                                     # all plugins
./build.ps1 -Plugin mstest-test-source-plugin   # one plugin (folder name or package ID)
```

Run `Get-Help ./build.ps1 -Detailed` for the other options.

## Security

Please report security issues privately, as described in [SECURITY.md](SECURITY.md).
