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

The workflow runs only from main, and in two jobs. The one that runs Scoop's installer, Scoop and
the souther it installs can only read; it updates and verifies the manifest and hands it on. The
one that can push runs nothing it downloaded, and does not take the first job's word for what it
wrote. It reads the latest release and its `SHA256SUMS` itself (`bin/latest-release.ps1`), builds
the manifest an update to that release has to be: main's, with that version, the URL main's
`autoupdate` template makes for it, and the hash `SHA256SUMS` gives that zip. The manifest it was
handed, read as Scoop reads it, has to mean exactly that one (`bin/check-manifest-change.ps1`).
What it commits and pushes is the manifest it built, in the text `bin/manifest-text.ps1` writes,
never the bytes it was handed. A release published between the two jobs fails the run, and the
next one picks it up. The push is not forced, so a main that moved in between is left as it is.

The install workflow holds the manifest main has on pull requests and on pushes to main. The update
workflow's own push starts no workflow, and what holds that commit is the install the first job
made of the same manifest. On every pull request it also
runs the update from a manifest whose version, URL and hash are set back to values no release has,
and holds the result as the pushing job would, without the push.

The other way to install on Windows is `install.ps1` in the compiler repository, which writes under
`%LOCALAPPDATA%` and owns its own path entry. Use one or the other, not both.
