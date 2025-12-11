query "top_opportunities" verb=GET {
  description = "Get trending opportunities by views and applications. Useful for discovering popular opportunities."

  input {
    text period?=week filters=trim {
      description = "Time period: day, week, month (default: week)"
    }

    text type? filters=trim {
      description = "Optional opportunity type filter (hackathon, job, grant, etc.)"
    }

    int limit?=10 filters=min:1|max:50 {
      description = "Number of results to return (max 50)"
    }
  }

  stack {
    // Calculate date range based on period
    var $now {
      value = "now"|to_ms
      description = "Current timestamp"
    }

    var $period_start {
      value = $now
      description = "Start of the period for filtering"
    }

    switch ($input.period|to_lower) {
      case ("day") {
        var.update $period_start {
          value = $now - 86400000
          description = "24 hours ago"
        }
      } break

      case ("week") {
        var.update $period_start {
          value = $now - 604800000
          description = "7 days ago"
        }
      } break

      case ("month") {
        var.update $period_start {
          value = $now - 2592000000
          description = "30 days ago"
        }
      } break

      default {
        var.update $period_start {
          value = $now - 604800000
          description = "Default to 7 days"
        }
      }
    }

    // Query opportunities - filter by type if provided
    db.query "opportunities" {
      where = $db.opportunities.expires_at ==? null || $db.opportunities.expires_at > "now"
      sort = {opportunities.view_count: "desc"}
      return = {type: "list"}
      description = "Get opportunities sorted by views"
    } as $all_opportunities

    // Filter by type if specified
    var $filtered_opportunities {
      value = $all_opportunities
      description = "Filtered opportunities"
    }

    conditional {
      if ($input.type != null && ($input.type|strlen) > 0) {
        var.update $filtered_opportunities {
          value = $all_opportunities|filter:$$.type == $input.type
        }
      }
    }

    // Calculate engagement score for each opportunity
    // Engagement score = views * 1 + applications * 10
    var $opportunities_with_engagement {
      value = $filtered_opportunities|map:{
        id: $$.id,
        title: $$.title,
        type: $$.type,
        description: ($$.description|substr:0:200) ~ "...",
        deadline: $$.deadline,
        prize_pool: $$.prize_pool,
        remote_eligible: $$.remote_eligible,
        application_url: $$.application_url,
        views: ($$.view_count|first_notnull:0),
        applications: ($$.application_count|first_notnull:0),
        engagement_score: (($$.view_count|first_notnull:0) * 1) + (($$.application_count|first_notnull:0) * 10)
      }
      description = "Opportunities with engagement scores"
    }

    // Sort by engagement score
    var $sorted_opportunities {
      value = $opportunities_with_engagement|sort:"engagement_score":"decimal":true
      description = "Sorted by engagement"
    }

    // Apply limit
    var $top_opportunities {
      value = $sorted_opportunities|slice:0:$input.limit
      description = "Top opportunities"
    }

    // Get match counts from matches table for each opportunity
    var $opportunities_with_matches {
      value = []
      description = "Opportunities with match statistics"
    }

    foreach ($top_opportunities) {
      each as $opp {
        db.query "matches" {
          where = $db.matches.opportunity_id == $opp.id
          return = {type: "count"}
          description = "Count matches for this opportunity"
        } as $match_count

        var $opp_with_stats {
          value = $opp|set:"match_count":$match_count
        }

        array.push $opportunities_with_matches {
          value = $opp_with_stats
        }
      }
    }
  }

  response = {
    success: true,
    period: $input.period,
    type_filter: $input.type,
    opportunities: $opportunities_with_matches
  }

  history = "inherit"
}
