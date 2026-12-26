# github

Open, list and comment on GitHub issues through the REST API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#github).

## Example

```canon
Comment & Description & Issue & Issues & Repository & Title from github

Counted = Text

Nothing -> Counted | Text ! Client & Environment
  ! Counted = "{Length(Issues(Repository = "acme/app"))}"

Nothing -> Opened | Text ! Client & Environment
  ! Opened = Issue(
    Description = "`canon run` stops on an empty file"
    & Repository = "acme/app"
    & Title = "Crash on an empty file"
  )

Opened = Issue

Run -> 0 | 1 ! Client & Environment & Output
  ! new Output
    = old Output
        then "{Link(Comment(Description = "Looking into it" & Issue = Opened()))}\n{Counted()} open issues"
```

A client for GitHub's REST API, written in Canon over the prelude's
HTTP client and JSON reading. Each call touches `Client` and
`Environment`, and signs in with the token in `GITHUB_TOKEN`.
`Issues(Repository = "owner/name")` lists the open issues,
`Issue(Description & Repository & Title)` opens one, and
`Comment(Description & Issue)` comments on it. An `Issue` carries
its `Title`, its `State` (`Closed` or `Open`), its `Link` on github.com
and its API `Endpoint`; a `Comment` its `Description` and `Link`. A
status other than 2xx is refused, with GitHub's message as the `Text`.
