# github

Open, list and comment on GitHub issues through the REST API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#github).

## Example

```canon
Comment * Description * Issue * Issues * Repository * Title <- github

Client * Environment * Stdout => Run {
    Repository("acme/app")
        -> Issue(
            Client
            * Description("`canon run` stops on an empty file")
            * Environment
            * Title("Crash on an empty file")
        )?
        -> Comment(Client * Description("Looking into it") * Environment)?
    Repository("acme/app")
        -> Issues(Client * Environment)?
        -> List((Issue) => String { Issue.Title })
        -> Length
        -> String
        -> Print(Stdout)
    Ok()
}
```

A client for GitHub's REST API, written in Canon over the prelude's
HTTP client and JSON reading. Each call takes the entry's `Client` and
`Environment`, and signs in with the token in `GITHUB_TOKEN`.
`Repository("owner/name") -> Issues(Client * Environment)?` lists the
open issues, `-> Issue(Client * Description(..) * Environment *
Title(..))?` opens one, and `issue -> Comment(Client * Description(..) *
Environment)?` comments on it. An `Issue` carries
its `Title`, its `State` (`Closed` or `Open`), its `Link` on github.com
and its API `Endpoint`; a `Comment` its `Description` and `Link`. A
status other than 2xx is the error, with GitHub's message.
