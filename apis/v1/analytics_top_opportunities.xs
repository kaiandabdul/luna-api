// Get trending opportunities by views and applications. Useful for discovering popular opportunities.
query analytics_top_opportunities verb=GET {
  input {
    // Time period: day, week, month (default: week)
    text period?=week filters=trim
  
    // Optional opportunity type filter (hackathon, job, grant, etc.)
    text type? filters=trim
  
    // Number of results to return (max 50)
    int limit?=10 filters=min:1|max:50
  }

  stack {
    // Calculate date range based on period
    // Current timestamp
    var $now {
      value = "now"|to_ms
    }
  
    // Start of the period for filtering
    var $period_start {
      value = $now
    }
  
    switch ($input.period|to_lower) {
      case ("day") {
        // 24 hours ago
        var.update $period_start {
          value = $now - 86400000
        }
      } break
    
      case ("week") {
        // 7 days ago
        var.update $period_start {
          value = $now - 604800000
        }
      } break
    
      case ("month") {
        // 30 days ago
        var.update $period_start {
          value = $now - 2592000000
        }
      } break
    
      default {
        // Default to 7 days
        var.update $period_start {
          value = $now - 604800000
        }
      }
    }
  
    // Query opportunities - filter by type if provided
    // Get opportunities sorted by views
    db.query opportunities {
      where = $db.opportunities.expires_at ==? null || $db.opportunities.expires_at > "now"
      sort = {opportunities.view_count: "desc"}
      return = {type: "list"}
    } as $all_opportunities
  
    // Filter by type if specified using foreach
    // Filtered opportunities
    var $filtered_opportunities {
      value = []
    }
  
    conditional {
      if ($input.type != null && ($input.type|strlen) > 0) {
        foreach ($all_opportunities) {
          each as $opp {
            conditional {
              if ($opp.type == $input.type) {
                array.push $filtered_opportunities {
                  value = $opp
                }
              }
            }
          }
        }
      }
    
      else {
        var.update $filtered_opportunities {
          value = $all_opportunities
        }
      }
    }
  
    // Calculate engagement score for each opportunity using foreach
    // Opportunities with engagement scores
    var $opportunities_with_engagement {
      value = []
    }
  
    foreach ($filtered_opportunities) {
      each as $opp {
        var $view_count {
          value = $opp.view_count|first_notnull:0
        }
      
        var $application_count {
          value = $opp.application_count|first_notnull:0
        }
      
        var $engagement_score {
          value = ($view_count * 1) + ($application_count * 10)
        }
      
        var $opp_with_engagement {
          value = {
            id              : $opp.id
            title           : $opp.title
            type            : $opp.type
            description     : ($opp.description|substr:0:200) ~ "..."
            deadline        : $opp.deadline
            prize_pool      : $opp.prize_pool
            remote_eligible : $opp.remote_eligible
            application_url : $opp.application_url
            views           : $view_count
            applications    : $application_count
            engagement_score: $engagement_score
          }
        }
      
        array.push $opportunities_with_engagement {
          value = $opp_with_engagement
        }
      }
    }
  
    // Sort by engagement score
    // Sorted by engagement
    var $sorted_opportunities {
      value = $opportunities_with_engagement
        |sort:"engagement_score":"decimal":true
    }
  
    // Apply limit
    // Top opportunities
    var $top_opportunities {
      value = $sorted_opportunities|slice:0:$input.limit
    }
  
    // Get match counts from matches table for each opportunity
    // Opportunities with match statistics
    var $opportunities_with_matches {
      value = []
    }
  
    foreach ($top_opportunities) {
      each as $opp {
        // Count matches for this opportunity
        db.query matches {
          where = $db.matches.opportunity_id == $opp.id
          return = {type: "count"}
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
    success      : true
    period       : $input.period
    type_filter  : $input.type
    opportunities: $opportunities_with_matches
  }
}