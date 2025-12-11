// Admin endpoint to trigger data sync from external sources.
query admin_sync_sources verb=POST {
  input {
    // Source to sync: devto, remoteok, or all
    text source?=all filters=trim|lower
  
    // Tag to search for on DEV.to (only used when source=devto)
    text devto_tag?=hackathon filters=trim
  
    // Maximum items per source
    int limit?=30 filters=min:1|max:100
  }

  stack {
    // Track results from each source
    var $results {
      value = []
    }
  
    var $total_ingested {
      value = 0
    }
  
    // Sync DEV.to with error handling
    conditional {
      if ($input.source == "devto" || $input.source == "all") {
        try_catch {
          try {
            function.run "integrations/fetch_devto_opportunities" {
              input = {tag: $input.devto_tag, per_page: $input.limit}
            } as $devto_result
          
            // Check if function returned success
            conditional {
              if ($devto_result.success) {
                array.push $results {
                  value = {
                    source        : "dev_community"
                    articles_found: $devto_result.articles_found
                    ingested_count: $devto_result.ingested_count
                  }
                }
              
                math.add $total_ingested {
                  value = $devto_result.ingested_count|first_notnull:0
                }
              }
            
              else {
                array.push $results {
                  value = {
                    source        : "dev_community"
                    articles_found: 0
                    ingested_count: 0
                    error         : $devto_result.error|first_notempty:"DEV.to sync failed"
                  }
                }
              }
            }
          }
        
          catch {
            array.push $results {
              value = {
                source        : "dev_community"
                articles_found: 0
                ingested_count: 0
                error         : "DEV.to sync encountered an error"
              }
            }
          }
        }
      }
    }
  
    // Sync RemoteOK with error handling
    conditional {
      if ($input.source == "remoteok" || $input.source == "all") {
        try_catch {
          try {
            function.run "integrations/fetch_remoteok_jobs" {
              input = {limit: $input.limit}
            } as $remoteok_result
          
            // Check if function returned success
            conditional {
              if ($remoteok_result.success) {
                array.push $results {
                  value = {
                    source        : "remoteok"
                    jobs_found    : $remoteok_result.jobs_found
                    ingested_count: $remoteok_result.ingested_count
                  }
                }
              
                math.add $total_ingested {
                  value = $remoteok_result.ingested_count|first_notnull:0
                }
              }
            
              else {
                array.push $results {
                  value = {
                    source        : "remoteok"
                    jobs_found    : 0
                    ingested_count: 0
                    error         : $remoteok_result.error|first_notempty:"RemoteOK sync failed"
                  }
                }
              }
            }
          }
        
          catch {
            array.push $results {
              value = {
                source        : "remoteok"
                jobs_found    : 0
                ingested_count: 0
                error         : "RemoteOK sync encountered an error"
              }
            }
          }
        }
      }
    }
  
    debug.log {
      value = "Sync complete: " ~ $total_ingested ~ " opportunities ingested from " ~ ($results|count) ~ " sources"
    }
  }

  response = {
    success       : true
    sources_synced: $results|count
    total_ingested: $total_ingested
    results       : $results
    message       : "Successfully synced " ~ $total_ingested ~ " opportunities"
  }
}