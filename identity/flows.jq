# flows.jq - one line per authentication flow in realm.json: its steps, in order
.authenticationFlows[] | .alias + ": " + ([.authenticationExecutions[] | .authenticator // .flowAlias] | join(", "))
