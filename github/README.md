# github

Open, list and comment on GitHub issues through the REST API.

Install it with the command and version on [the package index](https://almaju.github.io/canon-packages/#github).

## Example

```canon
Comment & Description & Issue & Issues & Repository & Title & Token from github

Counted = Text

Nothing -> Token | Text ! Environment
  ! Token = Required(EnvironmentVariable("GITHUB_TOKEN") & "GITHUB_TOKEN is not set")

Opened = Issue

Run -> Nothing | Text ! Client & Environment & Output
  ! new Output
    = old Output
        then "{Link(Comment(Description = "Looking into it" & Issue = Opened(Token()) & Token()))}\n{
               Counted(Token())
             } open issues"

Token -> Counted | Text ! Client
  ! Counted = "{Length(Issues(Repository = "acme/app" & Token))}"

Token -> Opened | Text ! Client
  ! Opened = Issue(
    Description = "`canon run` stops on an empty file"
    & Repository = "acme/app"
    & Title = "Crash on an empty file"
    & Token
  )
```

A client for GitHub's REST API, written in Canon over the prelude's
HTTP client and JSON reading. Each call touches `Client` and signs
in with the `Token` it is given; the program says where the token
comes from, here `GITHUB_TOKEN`.
`Issues(Repository = "owner/name" & Token)` lists the open issues,
`Issue(Description & Repository & Title & Token)` opens one, and
`Comment(Description & Issue & Token)` comments on it. An `Issue` carries
its `Title`, its `State` (`Closed` or `Open`), its `Link` on github.com
and its API `Endpoint`; a `Comment` its `Description` and `Link`. A
status other than 2xx is refused, with GitHub's message as the `Text`.
