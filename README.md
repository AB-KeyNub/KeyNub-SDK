# KeyNub License Dongle SDK

Host SDK for the [KeyNub](https://www.keynub.com) USB-C license dongle — language
bindings and samples over one core C library (`keynub_licdongle`, prefix `licd_`)
with a stable C ABI. Windows, Linux and macOS, with **no driver to install**: the
dongle is a vendor-defined USB HID device.

[![NuGet](https://img.shields.io/nuget/v/KeyNub.LicenseDongle?label=NuGet)](https://www.nuget.org/packages/KeyNub.LicenseDongle)
[![PyPI](https://img.shields.io/pypi/v/keynub-licdongle?label=PyPI)](https://pypi.org/project/keynub-licdongle/)
[![npm](https://img.shields.io/npm/v/%40keynub%2Flicdongle?label=npm)](https://www.npmjs.com/package/@keynub/licdongle)
[![JSR](https://img.shields.io/jsr/v/%40keynub/licdongle?label=JSR)](https://jsr.io/@keynub/licdongle)
[![Node-RED nodes](https://img.shields.io/npm/v/%40keynub%2Fnode-red-licdongle?label=Node-RED%20nodes)](https://www.npmjs.com/package/@keynub/node-red-licdongle)
[![Node-RED Flow Library](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fflows.nodered.org%2Fthings%3Fformat%3Djson%26term%3D%40keynub%2Fnode-red-licdongle&query=%24.data%5B0%5D%5B%27dist-tags%27%5D.latest&prefix=v&label=Node-RED%20Flow%20Library)](https://flows.nodered.org/node/@keynub/node-red-licdongle)
[![crates.io](https://img.shields.io/crates/v/keynub-licdongle?label=crates.io)](https://crates.io/crates/keynub-licdongle)
[![RubyGems](https://img.shields.io/gem/v/keynub_licdongle?label=RubyGems)](https://rubygems.org/gems/keynub_licdongle)
[![LuaRocks](https://img.shields.io/luarocks/v/ab-tools/keynub-licdongle?label=LuaRocks)](https://luarocks.org/modules/ab-tools/keynub-licdongle)
[![Packagist](https://img.shields.io/packagist/v/keynub/licdongle?label=Packagist)](https://packagist.org/packages/keynub/licdongle)
[![Maven Central](https://img.shields.io/maven-central/v/com.keynub/keynub-licdongle?label=Maven%20Central)](https://central.sonatype.com/artifact/com.keynub/keynub-licdongle)
[![PowerShell Gallery](https://img.shields.io/powershellgallery/v/KeyNub.LicenseDongle?label=PowerShell%20Gallery)](https://www.powershellgallery.com/packages/KeyNub.LicenseDongle)
[![Clojars](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fclojars.org%2Fapi%2Fartifacts%2Fcom.keynub%2Fkeynub-licdongle-clj&query=%24.latest_version&prefix=v&label=Clojars)](https://clojars.org/com.keynub/keynub-licdongle-clj)
[![Maven Central (Scala)](https://img.shields.io/maven-central/v/com.keynub/keynub-licdongle-scala_3?label=Maven%20Central%20%28Scala%29)](https://central.sonatype.com/artifact/com.keynub/keynub-licdongle-scala_3)
[![Scaladex](https://img.shields.io/maven-central/v/com.keynub/keynub-licdongle-scala_3?label=Scaladex)](https://index.scala-lang.org/ab-keynub/keynub-sdk)
[![Maven Central (Kotlin)](https://img.shields.io/maven-central/v/com.keynub/keynub-licdongle-kotlin?label=Maven%20Central%20%28Kotlin%29)](https://central.sonatype.com/artifact/com.keynub/keynub-licdongle-kotlin)
[![klibs.io](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fklibs.io%2Fproject%2FAB-KeyNub%2FKeyNub-SDK&search=Latest%20release%3C%2Fspan%3E%3Cspan%20class%3D%22%5B%5E%22%5D%2A%22%3E%28%5B0-9.%5D%2B%29&replace=v%241&label=klibs.io)](https://klibs.io/project/AB-KeyNub/KeyNub-SDK)
[![VIPM](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fwww.vipm.io%2Fpackage%2Fkeynub_licdongle%2F&search=%3Cstrong%3EVersion%3C%2Fstrong%3E%3C%2Ftd%3E%3Ctd%3E%28%5B0-9.%5D%2B%29%3C%2Ftd%3E&replace=v%241&label=VIPM)](https://www.vipm.io/package/keynub_licdongle/)
[![Go module](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fproxy.golang.org%2Fgithub.com%2F!a!b-!key!nub%2F!key!nub-!s!d!k%2Fbindings%2Fgo%2F%40latest&query=%24.Version&label=Go%20module&logo=go)](https://pkg.go.dev/github.com/AB-KeyNub/KeyNub-SDK/bindings/go)
[![Julia General](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2FJuliaRegistries%2FGeneral%2Fmaster%2FK%2FKeyNubLicenseDongle%2FVersions.toml&search=%5C%5B%22%28%5B0-9.%5D%2B%29%22%5C%5D%5Cs*git-tree-sha1%20%3D%20%22%5B0-9a-f%5D%2B%22%5Cs*%24&replace=v%241&label=Julia%20General&logo=julia)](https://juliahub.com/ui/Packages/General/KeyNubLicenseDongle)
[![pub.dev](https://img.shields.io/pub/v/keynub_licdongle?label=pub.dev)](https://pub.dev/packages/keynub_licdongle)
[![Swift Package Index](https://img.shields.io/github/v/tag/AB-KeyNub/KeyNub-SDK?filter=v*&sort=semver&label=Swift%20Package%20Index)](https://swiftpackageindex.com/AB-KeyNub/KeyNub-SDK)
[![Hex](https://img.shields.io/hexpm/v/keynub_licdongle?label=Hex)](https://hex.pm/packages/keynub_licdongle)
[![Hex (Gleam)](https://img.shields.io/hexpm/v/keynub_licdongle_gleam?label=Hex%20%28Gleam%29)](https://hex.pm/packages/keynub_licdongle_gleam)
[![opam](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fopam.ocaml.org%2Fpackages%2Fkeynub-licdongle%2F&search=keynub-licdongle%5C.%28%5B0-9%5D%5B0-9.%5D*%29&replace=v%241&label=opam)](https://opam.ocaml.org/packages/keynub-licdongle/)
[![DUB](https://img.shields.io/dub/v/keynub-licdongle?label=DUB)](https://code.dlang.org/packages/keynub-licdongle)
[![Hackage](https://img.shields.io/hackage/v/keynub-licdongle?label=Hackage)](https://hackage.haskell.org/package/keynub-licdongle)
[![Stackage](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fwww.stackage.org%2Fpackage%2Fkeynub-licdongle%2Fbadge%2Fnightly&search=%3E%28%5B0-9%5D%5B0-9.%5D%2A%29%3C%2Ftext%3E&replace=v%241&label=Stackage)](https://www.stackage.org/package/keynub-licdongle)
[![Alire](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Falire.ada.dev%2Fbadges%2Fkeynub_licdongle.json&query=%24.message&prefix=v&label=Alire)](https://alire.ada.dev/crates/keynub_licdongle)
[![Wolfram Paclet Repository](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fresources.wolframcloud.com%2FPacletRepository%2Fresources%2FKeyNub%2FKeyNubLicDongle%2F&search=shingleVersionHistory%5B%5Cs%5CS%5D%2A%3Fclass%3D%22name%22%3E%28%5B0-9.%5D%2B%29%3C&replace=v%241&label=Wolfram%20Paclet%20Repository)](https://resources.wolframcloud.com/PacletRepository/resources/KeyNub/KeyNubLicDongle/)
[![Nimble](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.nimpkgs.org%2Fpackages%2Fke%2Fkeynub_licdongle%2Fpkg.json&query=%24.meta.nimble.version&label=Nimble&logo=nim&prefix=v)](https://nimpkgs.org/#/pkg/keynub_licdongle)
[![CPAN](https://img.shields.io/cpan/v/KeyNub-LicDongle?label=CPAN)](https://metacpan.org/dist/KeyNub-LicDongle)
[![Lazarus OPM](https://img.shields.io/github/v/tag/AB-KeyNub/KeyNub-SDK?filter=v*&sort=semver&label=Lazarus%20OPM)](https://packages.lazarus-ide.org/)
[![CMake package](https://img.shields.io/github/v/tag/AB-KeyNub/KeyNub-SDK?filter=v*&sort=semver&label=CMake%20package)](NATIVES.md)
[![xmake](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fxmake-io%2Fxmake-repo%2Fmaster%2Fpackages%2Fk%2Fkeynub_licdongle%2Fxmake.lua&search=add_versions%5C%28%22%28%5B0-9.%5D%2B%29%22&replace=v%241&label=xmake)](https://packages.xmake.io/packages/keynub_licdongle)
[![Bazel Central Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fbazelbuild%2Fbazel-central-registry%2Fmain%2Fmodules%2Fkeynub_licdongle%2Fmetadata.json&query=%24.versions%5B-1%3A%5D&prefix=v&label=Bazel%20Central%20Registry)](https://registry.bazel.build/modules/keynub_licdongle)
[![NuGet](https://img.shields.io/nuget/v/KeyNub.LicenseDongle.Native?label=NuGet%20native)](https://www.nuget.org/packages/KeyNub.LicenseDongle.Native)
[![File Exchange](https://img.shields.io/github/v/tag/AB-KeyNub/KeyNub-SDK?filter=v*&sort=semver&label=File%20Exchange)](https://www.mathworks.com/matlabcentral/fileexchange/184704-keynub-license-dongle-for-matlab-and-simulink)
[![Zigistry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fapi.zigistry.dev%2Fpackages%2F%3Fq%3Dgh%2Fab-keynub%2Fkeynub-sdk&query=%24.latest_version&label=Zigistry)](https://zigistry.dev/packages/github/ab-keynub/keynub-sdk)
[![Shardbox](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fshardbox.org%2Fshards%2Fkeynub_licdongle&search=%3Ctitle%3Ekeynub_licdongle%40%28%5B0-9%5D%5B%5E%20%5D%2A%29%20on%20Shardbox&replace=v%241&label=Shardbox)](https://shardbox.org/shards/keynub_licdongle)
[![shards.info](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fshards.info%2Fgithub%2FAB-KeyNub%2FKeyNub-SDK%2F&search=page__subheading%22%3E%5Cs%2Av%28%5B0-9%5D%5B%5E%3C%5Cs%5D%2A%29&replace=v%241&label=shards.info)](https://shards.info/github/AB-KeyNub/KeyNub-SDK/)
[![Public Tcl Package Repository](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Ftclrepo.daidze.org%2Fapi%2Fv2%2Fpackages%2Flist_packages&search=repo%2Fkeynub_licdongle%2Ftcl%2F%28%5B0-9.%5D%2B%29%2F&replace=v%241&label=Public%20Tcl%20Package%20Repository)](https://tclrepo.daidze.org/)
[![Tcl/Tk Package Registry](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Ftcltk-registry.pages.dev%2Fmetadata%2Fpackages-meta.json&search=%22name%22%3A%22keynub_licdongle%22%5B%5E%5C%5D%5D%2A%3F%22latest_release%22%3A%22v%28%5B0-9.%5D%2B%29%22&replace=v%241&label=Tcl%2FTk%20Package%20Registry)](https://tcltk-pkgs.pages.dev/#/pkg/keynub_licdongle)
[![raku.land](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraku.land%2Fzef%3Aab-tools%2FKeyNub%3A%3ALicDongle&search=ver%26lt%3B%28%5B0-9.%5D%2B%29%26gt%3B%3Aauth%26lt%3Bzef%3Aab-tools&replace=v%241&label=raku.land)](https://raku.land/zef:ab-tools/KeyNub::LicDongle)
[![Racket packages](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fpkgs.racket-lang.org%2Fpackage%2Fkeynub-licdongle&search=%23racket-v%28%5B0-9.%5D%2B%29%3C&replace=v%241&label=Racket%20packages)](https://pkgs.racket-lang.org/package/keynub-licdongle)
[![SWI-Prolog packs](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fwww.swi-prolog.org%2Fpack%2Flist%3Fp%3Dkeynub_licdongle%26portray%3Dtrue&search=Latest%20version%3A%3C%2Fth%3E%3Ctd%3E%28%5B0-9.%5D%2B%29&replace=v%241&label=SWI-Prolog%20packs)](https://www.swi-prolog.org/pack/list?p=keynub_licdongle)
[![vpm](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2FAB-KeyNub%2FKeyNub-SDK%2Fmaster%2Fv.mod&search=version%3A%20%27%28%5B0-9.%5D%2B%29%27&replace=v%241&label=vpm)](https://vpm.vlang.io/packages/AB-KeyNub.licdongle)
[![DOI](https://img.shields.io/badge/DOI-10.5281%2Fzenodo.22860068-blue)](https://doi.org/10.5281/zenodo.22860068)
[![Chocolatey](https://img.shields.io/chocolatey/v/keynub-licd-tool?label=Chocolatey)](https://community.chocolatey.org/packages/keynub-licd-tool)
[![winget](https://img.shields.io/winget/v/KeyNub.LicdTool?label=winget)](https://github.com/microsoft/winget-pkgs/tree/master/manifests/k/KeyNub/LicdTool)
[![Ultralisp](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2FAB-KeyNub%2FKeyNub-SDK%2Fmaster%2Fbindings%2Fcommon-lisp%2Fkeynub-licdongle.asd&search=%3Aversion%20%22%28%5B0-9.%5D%2B%29%22&replace=v%241&label=Ultralisp)](https://ultralisp.org/projects/AB-KeyNub/KeyNub-SDK)
[![Quicklisp](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2FAB-KeyNub%2FKeyNub-SDK%2Fmaster%2Fbindings%2Fcommon-lisp%2Fkeynub-licdongle.asd&search=%3Aversion%20%22%28%5B0-9.%5D%2B%29%22&replace=v%241&label=Quicklisp)](https://github.com/quicklisp/quicklisp-projects/tree/master/projects/keynub-licdongle)
[![CRAN](https://img.shields.io/cran/v/KeyNubLicDongle?label=CRAN)](https://cran.r-project.org/package=KeyNubLicDongle)
[![r-universe](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fab-keynub.r-universe.dev%2Fapi%2Fpackages%2FKeyNubLicDongle&query=%24.Version&prefix=v&label=r-universe)](https://ab-keynub.r-universe.dev/KeyNubLicDongle)

> **Before you write your licensing check, read
> [`docs/integration-security.md`](docs/integration-security.md).** The dongle
> proves a genuine device is attached; it cannot stop an attacker patching the
> application that asks. An integration that branches on a boolean is bypassed
> trivially — feed something your application needs through
> `app_encrypt`/`app_decrypt` instead. That document is short, and it is the
> difference between real protection and a speed bump.

## Getting started

1. **Pick the native library** for your platform from [`natives/`](natives/) —
   [`NATIVES.md`](NATIVES.md) says which file is which.
2. **Install the binding** for your language, or drop its source into your project.
3. Enumerate, verify, open a session, read your licence data. Each binding's
   README shows the whole flow in a dozen lines.

The API surface is the same everywhere, because every binding is a thin layer over
the same ABI — declared in [`include/licdongle.h`](include/licdongle.h). Learn it
once.

## Languages

| Language | Binding | Sample | Package |
| --- | --- | --- | --- |
| C | [`include/licdongle.h`](include/licdongle.h) — CMake target `keynub::licdongle` | [`samples/c`](samples/c) | [![CMake package](https://img.shields.io/github/v/tag/AB-KeyNub/KeyNub-SDK?filter=v*&sort=semver&label=CMake%20package)](NATIVES.md) [![NuGet](https://img.shields.io/nuget/v/KeyNub.LicenseDongle.Native?label=NuGet%20native)](https://www.nuget.org/packages/KeyNub.LicenseDongle.Native) [![xmake](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fxmake-io%2Fxmake-repo%2Fmaster%2Fpackages%2Fk%2Fkeynub_licdongle%2Fxmake.lua&search=add_versions%5C%28%22%28%5B0-9.%5D%2B%29%22&replace=v%241&label=xmake)](https://packages.xmake.io/packages/keynub_licdongle) [![Bazel Central Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fbazelbuild%2Fbazel-central-registry%2Fmain%2Fmodules%2Fkeynub_licdongle%2Fmetadata.json&query=%24.versions%5B-1%3A%5D&prefix=v&label=Bazel%20Central%20Registry)](https://registry.bazel.build/modules/keynub_licdongle) |
| C++ | [`bindings/cpp`](bindings/cpp) — header-only RAII, C++11, CMake target `keynub::licdongle_cpp` | [`samples/cpp`](samples/cpp) | [![CMake package](https://img.shields.io/github/v/tag/AB-KeyNub/KeyNub-SDK?filter=v*&sort=semver&label=CMake%20package)](NATIVES.md) [![NuGet](https://img.shields.io/nuget/v/KeyNub.LicenseDongle.Native?label=NuGet%20native)](https://www.nuget.org/packages/KeyNub.LicenseDongle.Native) [![xmake](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fxmake-io%2Fxmake-repo%2Fmaster%2Fpackages%2Fk%2Fkeynub_licdongle%2Fxmake.lua&search=add_versions%5C%28%22%28%5B0-9.%5D%2B%29%22&replace=v%241&label=xmake)](https://packages.xmake.io/packages/keynub_licdongle) [![Bazel Central Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fbazelbuild%2Fbazel-central-registry%2Fmain%2Fmodules%2Fkeynub_licdongle%2Fmetadata.json&query=%24.versions%5B-1%3A%5D&prefix=v&label=Bazel%20Central%20Registry)](https://registry.bazel.build/modules/keynub_licdongle) |
| flat API | [`bindings/flat`](bindings/flat) — integer handles, no callbacks | [`samples/flat`](samples/flat) | — |
| C# / VB.NET / F# | [`bindings/dotnet`](bindings/dotnet) — `KeyNub.LicenseDongle` | [`samples/csharp`](samples/csharp), [`samples/vbnet`](samples/vbnet), [`samples/fsharp`](samples/fsharp) | [![NuGet](https://img.shields.io/nuget/v/KeyNub.LicenseDongle?label=NuGet)](https://www.nuget.org/packages/KeyNub.LicenseDongle) |
| PowerShell | [`bindings/powershell`](bindings/powershell) — module `KeyNub.LicenseDongle`, Windows PowerShell 5.1 and PowerShell 7 | [`samples/powershell`](samples/powershell) | [![PowerShell Gallery](https://img.shields.io/powershellgallery/v/KeyNub.LicenseDongle?label=PowerShell%20Gallery)](https://www.powershellgallery.com/packages/KeyNub.LicenseDongle) |
| Python | [`bindings/python`](bindings/python) — `keynub-licdongle`, ctypes, plus the `licd-tool` CLI | [`samples/python`](samples/python) | [![PyPI](https://img.shields.io/pypi/v/keynub-licdongle?label=PyPI)](https://pypi.org/project/keynub-licdongle/) |
| Java | [`bindings/java`](bindings/java) — JNA, Java 17+ | [`samples/java`](samples/java) | [![Maven Central](https://img.shields.io/maven-central/v/com.keynub/keynub-licdongle?label=Maven%20Central)](https://central.sonatype.com/artifact/com.keynub/keynub-licdongle) |
| Clojure | [`bindings/clojure`](bindings/clojure) — `com.keynub/keynub-licdongle-clj`, over the Java binding | [`samples/clojure`](samples/clojure) | [![Clojars](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fclojars.org%2Fapi%2Fartifacts%2Fcom.keynub%2Fkeynub-licdongle-clj&query=%24.latest_version&prefix=v&label=Clojars)](https://clojars.org/com.keynub/keynub-licdongle-clj) |
| Scala | [`bindings/scala`](bindings/scala) — `com.keynub:keynub-licdongle-scala_3`, Scala 3 over the Java binding | [`samples/scala`](samples/scala) | [![Maven Central (Scala)](https://img.shields.io/maven-central/v/com.keynub/keynub-licdongle-scala_3?label=Maven%20Central%20%28Scala%29)](https://central.sonatype.com/artifact/com.keynub/keynub-licdongle-scala_3) [![Scaladex](https://img.shields.io/maven-central/v/com.keynub/keynub-licdongle-scala_3?label=Scaladex)](https://index.scala-lang.org/ab-keynub/keynub-sdk) |
| Kotlin | [`bindings/kotlin`](bindings/kotlin) — `com.keynub:keynub-licdongle-kotlin`, Kotlin Multiplatform (JVM and Kotlin/Native) over the flat API | [`samples/kotlin`](samples/kotlin) | [![Maven Central (Kotlin)](https://img.shields.io/maven-central/v/com.keynub/keynub-licdongle-kotlin?label=Maven%20Central%20%28Kotlin%29)](https://central.sonatype.com/artifact/com.keynub/keynub-licdongle-kotlin) [![klibs.io](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fklibs.io%2Fproject%2FAB-KeyNub%2FKeyNub-SDK&search=Latest%20release%3C%2Fspan%3E%3Cspan%20class%3D%22%5B%5E%22%5D%2A%22%3E%28%5B0-9.%5D%2B%29&replace=v%241&label=klibs.io)](https://klibs.io/project/AB-KeyNub/KeyNub-SDK) |
| Groovy | the Java binding, through `@Grab` | [`samples/groovy`](samples/groovy) | [![Maven Central](https://img.shields.io/maven-central/v/com.keynub/keynub-licdongle?label=Maven%20Central)](https://central.sonatype.com/artifact/com.keynub/keynub-licdongle) |
| Delphi / Free Pascal | [`bindings/delphi`](bindings/delphi) | [`samples/delphi`](samples/delphi) | [![Lazarus OPM](https://img.shields.io/github/v/tag/AB-KeyNub/KeyNub-SDK?filter=v*&sort=semver&label=Lazarus%20OPM)](https://packages.lazarus-ide.org/) |
| Visual Basic 6 / VBScript | [`bindings/com`](bindings/com) — COM object `KeyNub.Dongle` | [`samples/vb6`](samples/vb6) | — |
| twinBASIC | [`bindings/com`](bindings/com) | [`samples/twinbasic`](samples/twinbasic) | — |
| Excel / VBA | [`bindings/vba`](bindings/vba) | [`samples/vba`](samples/vba) | — |
| MATLAB / Simulink | [`bindings/matlab`](bindings/matlab) — MEX gateway, incl. MATLAB Coder output; runs in GNU Octave | [`samples/matlab`](samples/matlab), [`samples/simulink`](samples/simulink) | [![File Exchange](https://img.shields.io/github/v/tag/AB-KeyNub/KeyNub-SDK?filter=v*&sort=semver&label=File%20Exchange)](https://www.mathworks.com/matlabcentral/fileexchange/184704-keynub-license-dongle-for-matlab-and-simulink) |
| Wolfram Language | [`bindings/wolfram`](bindings/wolfram) — paclet over `ForeignFunctionLoad`, flat API | [`samples/wolfram`](samples/wolfram) | [![Wolfram Paclet Repository](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fresources.wolframcloud.com%2FPacletRepository%2Fresources%2FKeyNub%2FKeyNubLicDongle%2F&search=shingleVersionHistory%5B%5Cs%5CS%5D%2A%3Fclass%3D%22name%22%3E%28%5B0-9.%5D%2B%29%3C&replace=v%241&label=Wolfram%20Paclet%20Repository)](https://resources.wolframcloud.com/PacletRepository/resources/KeyNub/KeyNubLicDongle/) |
| LabVIEW | [`bindings/labview`](bindings/labview) — VI library (LabVIEW 2026, 64-bit) and the import header | [`samples/labview`](samples/labview) | [![VIPM](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fwww.vipm.io%2Fpackage%2Fkeynub_licdongle%2F&search=%3Cstrong%3EVersion%3C%2Fstrong%3E%3C%2Ftd%3E%3Ctd%3E%28%5B0-9.%5D%2B%29%3C%2Ftd%3E&replace=v%241&label=VIPM)](https://www.vipm.io/package/keynub_licdongle/) |
| Node.js / Electron | [`bindings/nodejs`](bindings/nodejs) — `@keynub/licdongle` | [`samples/nodejs`](samples/nodejs) | [![npm](https://img.shields.io/npm/v/%40keynub%2Flicdongle?label=npm)](https://www.npmjs.com/package/@keynub/licdongle) [![Node-RED nodes](https://img.shields.io/npm/v/%40keynub%2Fnode-red-licdongle?label=Node-RED%20nodes)](https://www.npmjs.com/package/@keynub/node-red-licdongle) [![Node-RED Flow Library](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fflows.nodered.org%2Fthings%3Fformat%3Djson%26term%3D%40keynub%2Fnode-red-licdongle&query=%24.data%5B0%5D%5B%27dist-tags%27%5D.latest&prefix=v&label=Node-RED%20Flow%20Library)](https://flows.nodered.org/node/@keynub/node-red-licdongle) |
| Deno | [`bindings/deno`](bindings/deno) — `@keynub/licdongle` on JSR, `Deno.dlopen` over the flat API | [`samples/deno`](samples/deno) | [![JSR](https://img.shields.io/jsr/v/%40keynub/licdongle?label=JSR)](https://jsr.io/@keynub/licdongle) |
| Go | [`bindings/go`](bindings/go) — cgo, `errors.Is` sentinels | [`samples/go`](samples/go) | [![Go module](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fproxy.golang.org%2Fgithub.com%2F!a!b-!key!nub%2F!key!nub-!s!d!k%2Fbindings%2Fgo%2F%40latest&query=%24.Version&label=Go%20module&logo=go)](https://pkg.go.dev/github.com/AB-KeyNub/KeyNub-SDK/bindings/go) |
| Rust | [`bindings/rust`](bindings/rust) — `keynub-licdongle`, no dependencies | [`samples/rust`](samples/rust) | [![crates.io](https://img.shields.io/crates/v/keynub-licdongle?label=crates.io)](https://crates.io/crates/keynub-licdongle) |
| Ruby | [`bindings/ruby`](bindings/ruby) — stdlib Fiddle, no gems | [`samples/ruby`](samples/ruby) | [![RubyGems](https://img.shields.io/gem/v/keynub_licdongle?label=RubyGems)](https://rubygems.org/gems/keynub_licdongle) |
| PHP | [`bindings/php`](bindings/php) — bundled FFI, no PECL module | [`samples/php`](samples/php) | [![Packagist](https://img.shields.io/packagist/v/keynub/licdongle?label=Packagist)](https://packagist.org/packages/keynub/licdongle) |
| Perl | [`bindings/perl`](bindings/perl) — `FFI::Platypus` | [`samples/perl`](samples/perl) | [![CPAN](https://img.shields.io/cpan/v/KeyNub-LicDongle?label=CPAN)](https://metacpan.org/dist/KeyNub-LicDongle) |
| Lua | [`bindings/lua`](bindings/lua) — LuaJIT FFI | [`samples/lua`](samples/lua) | [![LuaRocks](https://img.shields.io/luarocks/v/ab-tools/keynub-licdongle?label=LuaRocks)](https://luarocks.org/modules/ab-tools/keynub-licdongle) |
| Fortran | [`bindings/fortran`](bindings/fortran) — F2003 `iso_c_binding` | [`samples/fortran`](samples/fortran) | — |
| COBOL | [`bindings/cobol`](bindings/cobol) — copybook, GnuCOBOL | [`samples/cobol`](samples/cobol) | — |
| Ada | [`bindings/ada`](bindings/ada) — Alire crate `keynub_licdongle`, library loaded at run time | [`samples/ada`](samples/ada) | [![Alire](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Falire.ada.dev%2Fbadges%2Fkeynub_licdongle.json&query=%24.message&prefix=v&label=Alire)](https://alire.ada.dev/crates/keynub_licdongle) |
| Zig | [`bindings/zig`](bindings/zig) — `@cImport` compiles the real header | [`samples/zig`](samples/zig) | [![Zigistry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fapi.zigistry.dev%2Fpackages%2F%3Fq%3Dgh%2Fab-keynub%2Fkeynub-sdk&query=%24.latest_version&label=Zigistry)](https://zigistry.dev/packages/github/ab-keynub/keynub-sdk) |
| Swift | [`bindings/swift`](bindings/swift) — `KeyNubLicDongle`, SwiftPM package at the repository root | [`samples/swift`](samples/swift) | [![Swift Package Index](https://img.shields.io/github/v/tag/AB-KeyNub/KeyNub-SDK?filter=v*&sort=semver&label=Swift%20Package%20Index)](https://swiftpackageindex.com/AB-KeyNub/KeyNub-SDK) |
| Dart / Flutter | [`bindings/dart`](bindings/dart) — `keynub_licdongle`, `dart:ffi` | [`samples/dart`](samples/dart) | [![pub.dev](https://img.shields.io/pub/v/keynub_licdongle?label=pub.dev)](https://pub.dev/packages/keynub_licdongle) |
| Julia | [`bindings/julia`](bindings/julia) — `ccall`, no packages | [`samples/julia`](samples/julia) | [![Julia General](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2FJuliaRegistries%2FGeneral%2Fmaster%2FK%2FKeyNubLicenseDongle%2FVersions.toml&search=%5C%5B%22%28%5B0-9.%5D%2B%29%22%5C%5D%5Cs*git-tree-sha1%20%3D%20%22%5B0-9a-f%5D%2B%22%5Cs*%24&replace=v%241&label=Julia%20General&logo=julia)](https://juliahub.com/ui/Packages/General/KeyNubLicenseDongle) |
| R | [`bindings/r`](bindings/r) — `KeyNubLicDongle`, a C layer compiled at install | [`samples/r`](samples/r) | [![CRAN](https://img.shields.io/cran/v/KeyNubLicDongle?label=CRAN)](https://cran.r-project.org/package=KeyNubLicDongle) [![r-universe](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fab-keynub.r-universe.dev%2Fapi%2Fpackages%2FKeyNubLicDongle&query=%24.Version&prefix=v&label=r-universe)](https://ab-keynub.r-universe.dev/KeyNubLicDongle) |
| Haskell | [`bindings/haskell`](bindings/haskell) — `keynub-licdongle`, pure Haskell over the flat API | [`samples/haskell`](samples/haskell) | [![Hackage](https://img.shields.io/hackage/v/keynub-licdongle?label=Hackage)](https://hackage.haskell.org/package/keynub-licdongle) [![Stackage](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fwww.stackage.org%2Fpackage%2Fkeynub-licdongle%2Fbadge%2Fnightly&search=%3E%28%5B0-9%5D%5B0-9.%5D%2A%29%3C%2Ftext%3E&replace=v%241&label=Stackage)](https://www.stackage.org/package/keynub-licdongle) |
| OCaml | [`bindings/ocaml`](bindings/ocaml) — `keynub-licdongle`, `ctypes-foreign` over the flat API | [`samples/ocaml`](samples/ocaml) | [![opam](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fopam.ocaml.org%2Fpackages%2Fkeynub-licdongle%2F&search=keynub-licdongle%5C.%28%5B0-9%5D%5B0-9.%5D*%29&replace=v%241&label=opam)](https://opam.ocaml.org/packages/keynub-licdongle/) |
| Elixir | [`bindings/elixir`](bindings/elixir) — `keynub_licdongle`, a small NIF over the flat API | [`samples/elixir`](samples/elixir) | [![Hex](https://img.shields.io/hexpm/v/keynub_licdongle?label=Hex)](https://hex.pm/packages/keynub_licdongle) |
| Gleam | [`bindings/gleam`](bindings/gleam) — `keynub_licdongle_gleam`, typed Gleam over the Elixir package | [`samples/gleam`](samples/gleam) | [![Hex (Gleam)](https://img.shields.io/hexpm/v/keynub_licdongle_gleam?label=Hex%20%28Gleam%29)](https://hex.pm/packages/keynub_licdongle_gleam) |
| D | [`bindings/d`](bindings/d) — `keynub-licdongle`, `extern(C)` over the flat API, dub package at the repository root | [`samples/d`](samples/d) | [![DUB](https://img.shields.io/dub/v/keynub-licdongle?label=DUB)](https://code.dlang.org/packages/keynub-licdongle) |
| Crystal | [`bindings/crystal`](bindings/crystal) — `keynub_licdongle`, function pointers over the flat API, shard at the repository root | [`samples/crystal`](samples/crystal) | [![Shardbox](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fshardbox.org%2Fshards%2Fkeynub_licdongle&search=%3Ctitle%3Ekeynub_licdongle%40%28%5B0-9%5D%5B%5E%20%5D%2A%29%20on%20Shardbox&replace=v%241&label=Shardbox)](https://shardbox.org/shards/keynub_licdongle) [![shards.info](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fshards.info%2Fgithub%2FAB-KeyNub%2FKeyNub-SDK%2F&search=page__subheading%22%3E%5Cs%2Av%28%5B0-9%5D%5B%5E%3C%5Cs%5D%2A%29&replace=v%241&label=shards.info)](https://shards.info/github/AB-KeyNub/KeyNub-SDK/) |
| Tcl | [`bindings/tcl`](bindings/tcl) — `keynub_licdongle`, pure Tcl over cffi and the flat API | [`samples/tcl`](samples/tcl) | [![Public Tcl Package Repository](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Ftclrepo.daidze.org%2Fapi%2Fv2%2Fpackages%2Flist_packages&search=repo%2Fkeynub_licdongle%2Ftcl%2F%28%5B0-9.%5D%2B%29%2F&replace=v%241&label=Public%20Tcl%20Package%20Repository)](https://tclrepo.daidze.org/) [![Tcl/Tk Package Registry](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Ftcltk-registry.pages.dev%2Fmetadata%2Fpackages-meta.json&search=%22name%22%3A%22keynub_licdongle%22%5B%5E%5C%5D%5D%2A%3F%22latest_release%22%3A%22v%28%5B0-9.%5D%2B%29%22&replace=v%241&label=Tcl%2FTk%20Package%20Registry)](https://tcltk-pkgs.pages.dev/#/pkg/keynub_licdongle) |
| Raku | [`bindings/raku`](bindings/raku) — `KeyNub::LicDongle`, NativeCall over the flat API | [`samples/raku`](samples/raku) | [![raku.land](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraku.land%2Fzef%3Aab-tools%2FKeyNub%3A%3ALicDongle&search=ver%26lt%3B%28%5B0-9.%5D%2B%29%26gt%3B%3Aauth%26lt%3Bzef%3Aab-tools&replace=v%241&label=raku.land)](https://raku.land/zef:ab-tools/KeyNub::LicDongle) |
| Racket | [`bindings/racket`](bindings/racket) — `keynub-licdongle`, `ffi/unsafe` over the flat API | [`samples/racket`](samples/racket) | [![Racket packages](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fpkgs.racket-lang.org%2Fpackage%2Fkeynub-licdongle&search=%23racket-v%28%5B0-9.%5D%2B%29%3C&replace=v%241&label=Racket%20packages)](https://pkgs.racket-lang.org/package/keynub-licdongle) |
| Common Lisp | [`bindings/common-lisp`](bindings/common-lisp) — ASDF system `keynub-licdongle`, CFFI over the flat API | [`samples/common-lisp`](samples/common-lisp) | [![Ultralisp](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2FAB-KeyNub%2FKeyNub-SDK%2Fmaster%2Fbindings%2Fcommon-lisp%2Fkeynub-licdongle.asd&search=%3Aversion%20%22%28%5B0-9.%5D%2B%29%22&replace=v%241&label=Ultralisp)](https://ultralisp.org/projects/AB-KeyNub/KeyNub-SDK) [![Quicklisp](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2FAB-KeyNub%2FKeyNub-SDK%2Fmaster%2Fbindings%2Fcommon-lisp%2Fkeynub-licdongle.asd&search=%3Aversion%20%22%28%5B0-9.%5D%2B%29%22&replace=v%241&label=Quicklisp)](https://github.com/quicklisp/quicklisp-projects/tree/master/projects/keynub-licdongle) |
| SWI-Prolog | [`bindings/prolog`](bindings/prolog) — pack `keynub_licdongle`, a foreign module over the flat API | [`samples/prolog`](samples/prolog) | [![SWI-Prolog packs](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fwww.swi-prolog.org%2Fpack%2Flist%3Fp%3Dkeynub_licdongle%26portray%3Dtrue&search=Latest%20version%3A%3C%2Fth%3E%3Ctd%3E%28%5B0-9.%5D%2B%29&replace=v%241&label=SWI-Prolog%20packs)](https://www.swi-prolog.org/pack/list?p=keynub_licdongle) |
| V | [`bindings/v`](bindings/v) — module `keynub_licdongle`, over the flat API | [`samples/v`](samples/v) | [![vpm](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2FAB-KeyNub%2FKeyNub-SDK%2Fmaster%2Fv.mod&search=version%3A%20%27%28%5B0-9.%5D%2B%29%27&replace=v%241&label=vpm)](https://vpm.vlang.io/packages/AB-KeyNub.licdongle) |
| Odin | [`bindings/odin`](bindings/odin) — package `keynub_licdongle`, over the flat API through `core:dynlib` | [`samples/odin`](samples/odin) | — |
| Nim | [`bindings/nim`](bindings/nim) — `importc` over `dynlib` | [`samples/nim`](samples/nim) | [![Nimble](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.nimpkgs.org%2Fpackages%2Fke%2Fkeynub_licdongle%2Fpkg.json&query=%24.meta.nimble.version&label=Nimble&logo=nim&prefix=v)](https://nimpkgs.org/#/pkg/keynub_licdongle) |

Every sample carries the exact command that builds and runs it in its header
comment, including which native library it wants. Every binding comes with a
stand-in test that exercises every call of the binding against a stand-in for the
C library, so it runs without a dongle; the binding's README gives the command.
LabVIEW also has a ready-made VI library
([`bindings/labview/keynub_licdongle`](bindings/labview/keynub_licdongle), saved in
LabVIEW 2026, 64-bit); Excel ships a `.bas` rather than an `.xlsm` so that the code
can be reviewed in a diff.

Environments that cannot express the core ABI — LabVIEW, VBA, COBOL — go through
a **flat companion API** ([`bindings/flat`](bindings/flat)): one self-contained
library with integer handles, caller-allocated buffers and no callbacks.

Visual Basic 6 gets a COM object rather than `Declare` statements for a specific
reason: VB6's `Declare` emits **stdcall** while the flat API is **cdecl**. That is
harmless in a 64-bit process and a stack-drifting mismatch in a 32-bit one, and
VB6 is 32-bit only. Going through an object removes the question — and adds a
handle that closes itself and failures that raise with a real `Err.Description`.

## Command-Line Tool

[`tools/licd-tool`](tools/licd-tool) is one executable with the core built in: list and inspect
dongles, verify them, read and write records, read and increment counters, and encrypt data
that only a dongle can decrypt, from a script or a terminal. On Windows,
`winget install KeyNub.LicdTool` or `choco install keynub-licd-tool` installs the signed
build for the machine's architecture;
the same builds are in [`natives/`](natives/) (`win-x64/licd-tool.exe`,
`win-x86/licd-tool.exe`). Elsewhere it builds with CMake against the static library in
`natives/`.

[![Chocolatey](https://img.shields.io/chocolatey/v/keynub-licd-tool?label=Chocolatey)](https://community.chocolatey.org/packages/keynub-licd-tool) [![winget](https://img.shields.io/winget/v/KeyNub.LicdTool?label=winget)](https://github.com/microsoft/winget-pkgs/tree/master/manifests/k/KeyNub/LicdTool)

## Where the licence check belongs

The shortest useful version of `docs/integration-security.md`:

```
// Weak — one patched branch defeats it, in any language.
if (dongle.IsGenuine) enableFeature();

// Strong — the data your program needs only exists with the dongle present.
coefficients = dongle.AppDecrypt(blobShippedWithYourInstaller);
```

Encrypt the constants, tables, thresholds or key material your application cannot compute. Ship them encrypted. Decrypt them through the dongle at
run time. Then removing the check does not unlock the feature — it removes the
feature's input.

## Writing to a Dongle at a Customer's Site

Your licence server can write to a dongle plugged into a customer's machine while
your write-auth key stays on the server. The server opens the dongle with
`licd_open_relayed` and writes as it would locally; your application passes each
message to the dongle with `licd_relay_forward` and sends the reply back. The
session is encrypted between your server and the dongle, so your application
needs no key and cannot change what is written. The `remote_write` samples show
both halves; [`samples/python/remote_write.py`](samples/python/remote_write.py)
runs them over HTTP.

## Trust root

`verify_genuine` validates the device certificate chain against the KeyNub
production root CA, whose public certificate is compiled into the released library —
so a substituted device fails verification and your application supplies nothing and
manages no root. `licd_set_trust_root` (or the equivalent on your binding) overrides
the built-in root, which only vendor tooling needs.

## Security Architecture

The whitepaper behind this SDK covers scope and product boundary, assets,
threat model, environment assumptions, security objectives, the mechanisms
that meet them, a cryptographic inventory, key management, per-mechanism
verification status and the limitations.

- [Security architecture](https://www.keynub.com/security/architecture/) — the whitepaper as a page
- [KeyNub Security Architecture (PDF)](https://www.keynub.com/wp-content/uploads/KeyNub-Security-Architecture.pdf) — the dated document
- [![DOI](https://img.shields.io/badge/DOI-10.5281%2Fzenodo.22860068-blue)](https://doi.org/10.5281/zenodo.22860068) — the archived record on Zenodo, CC BY-ND 4.0

Cite it as: AB-Tools GmbH (2026). *KeyNub USB-C License Dongle: Security
Architecture*. Rev. 1.1. Zenodo. <https://doi.org/10.5281/zenodo.22860069>

## Licence

Everything in this repository — the bindings, the samples and the C ABI
header — is Apache-2.0. See [`LICENSE`](LICENSE), [`NOTICE`](NOTICE) and
[`THIRD-PARTY-NOTICES.txt`](THIRD-PARTY-NOTICES.txt) for the dependency licence
elections.

The prebuilt native libraries in [`natives/`](natives/) are not covered by that
licence; their terms are in [`BINARY-LICENSE.txt`](BINARY-LICENSE.txt). You can
use them from an Apache-2.0 binding in a closed-source application either way —
that is what they are for.

Security reports: [`SECURITY.md`](SECURITY.md).

## Linux

Install [`packaging/linux/99-keynub-dongle.rules`](packaging/linux/99-keynub-dongle.rules)
into `/etc/udev/rules.d/` so the device is reachable without root. It is a
permission rule, **not** a driver — nothing is compiled or loaded into the kernel.
