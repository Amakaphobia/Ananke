.[$entry]
| if . == null then
    "No concrete option instance"
  elif .origin == "unset" then
    "No active definition"
  else
    (if has("current") then "Current Boolean: \(.current)" else empty end),
    "Winning priority: \(.priority)",
    (if .origin == "default" then
       "Using declared default"
     else
       (if .origin == "merged-default" then
          "Contributing files (including declared default)"
        else
          "Configured in"
        end),
       (.files[] | "  \(.)")
     end)
  end
