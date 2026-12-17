# scoop-souther

A [Scoop](https://scoop.sh) bucket for the [Souther](https://github.com/souther-lang/souther)
command line.

```powershell
scoop bucket add souther https://github.com/souther-lang/scoop-souther
scoop install souther
```

What this installs is the Windows distribution that carries its own runtime, so the machine needs no
JDK to run a build. Scoop owns the shim, the path entry and the uninstall; this repository is the
manifest and nothing else.

`souther japi` reads javadoc through a compiler, so that one command needs a JDK on the machine even
though nothing else here does.

## What the manifest says

`extract_dir` is `souther` because the archive holds one directory of that name, and `bin` is the
executable inside it. `checkver` reads the newest release off GitHub and `autoupdate` writes the
version, the URL and the hash, so a new Souther reaches this bucket without an edit by hand.

The update workflow runs them every four hours and on demand (`bin/update.ps1`). main is the bucket
users read, so what it writes is held before it is pushed there (`bin/verify-manifest.ps1`): the
hash has to be the line for the zip in the release's `SHA256SUMS`, Scoop has to install it on a
Windows runner, and `souther --version` has to name the version. A release that does not install
through this manifest fails that run and leaves main where it was. An update that ends at any other
version than the latest release fails too, rather than changing nothing in silence.

The install workflow holds the manifest main has on every change, and on every pull request it also
runs the update from a manifest set back to a version no release has, without the push.

The other way to install on Windows is `install.ps1` in the compiler repository, which writes under
`%LOCALAPPDATA%` and owns its own path entry. Use one or the other, not both.
