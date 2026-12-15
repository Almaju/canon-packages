# github

Open, list and comment on GitHub issues through the REST API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#github).

## Example

```canon
Comment <- github
Description <- github
Issue <- github
Issues <- github
Repository <- github
Title <- github

Unit => Program {
    Repository("acme/app")
        -> Issue(
            Description("`canon run` stops on an empty file")
            * Title("Crash on an empty file")
        )?
        -> Comment(Description("Looking into it"))?
    Repository("acme/app")
        -> Issues?
        -> Mapped((Issue) => String { Issue.Title })
        -> Length
        -> String
        -> Print
    Ok()
}
```

A client for GitHub's REST API, written in Canon over the prelude's
HTTP client and JSON reading. It signs in with the token in
`GITHUB_TOKEN`. `Repository("owner/name") -> Issues?` lists the open
issues, `-> Issue(Description(..) * Title(..))?` opens one, and
`issue -> Comment(Description(..))?` comments on it. An `Issue` carries
its `Title`, its `State` (`Closed` or `Open`), its `Link` on github.com
and its API `Endpoint`; a `Comment` its `Description` and `Link`. A
status other than 2xx is the error, with GitHub's message.
