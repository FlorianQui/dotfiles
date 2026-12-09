module todo {

  ## List todos and filter by feature
  # Uses the `todos()` revset alias defined in jujutsu.nix
  #
  export def "todo list" [
    feature?: string # Feature to filter
  ] {
    let revset = if ($feature | is-empty) {
      "todos()"
    } else {
      "todos() & description(substring:\"todo(" + $feature + ")\")"
    }

    (jj log
      -r $revset
      --reversed
      --no-pager
      --no-graph
    )
  }

  ## Create todo with a feature and a message
  # It will create the todo after the rev you passed (default: `main`)
  #
  export def "todo new" [
    feature: string # Todo's feature ( `todo($feature):` )
    message?: string # Todo's message ( `todo($feature): $message` )
    --after(-a): string = "main" # Rev to place the todo after
  ] {
    if ($message | is-not-empty) {
      (jj new
        --message $"todo\(($feature)\): ($message)"
        --no-edit
        $after
      )
    } else {
      (jj new
        --message $"todo\(($feature)\): "
        $after
      )

      (jj describe @)
    }

  }

  ## Edit todo
  # It will rebase the todo to the destination you passed (default: `main`) and edit it
  #
  export def "todo edit" [
    rev: string # Todo's revision
    --destination(-d): string = "main" # Rev to rebase into
  ] {
    (jj rebase
      -r $rev
      -o $destination
    )

    (jj edit $rev)

    (jj describe)
  }
}
export use todo *
