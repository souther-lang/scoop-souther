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
executable inside it. `checkver` reads the newest release off GitHub and `autoupdate` takes the hash
from the `SHA256SUMS` that release publishes, so a new Souther reaches this bucket by rewriting the
version rather than by hand. What runs them is the excavator workflow, every four hours and on
demand: it commits the new version to main. Every change to main is then installed with Scoop on a
Windows runner and `souther --version` is held to the version the manifest names, so a release that
does not install through this manifest is seen there rather than by a user.

The other way to install on Windows is `install.ps1` in the compiler repository, which writes under
`%LOCALAPPDATA%` and owns its own path entry. Use one or the other, not both.
