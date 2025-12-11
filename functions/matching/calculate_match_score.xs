function "matching/calculate_match_score" {
  description = "Calculates the match score between a developer profile and an opportunity using weighted scoring algorithm. Skill matching (40%), Experience level (30%), Interest alignment (20%), Location preference (10%), plus deadline proximity bonus."

  input {
    text[] developer_skills {
      description = "Array of developer's skills"
    }

    text developer_experience_level {
      description = "Developer's experience level: beginner, intermediate, advanced, expert"
    }

    text[] developer_interests {
      description = "Array of developer's interests"
    }

    text developer_location? {
      description = "Developer's location"
    }

    bool developer_willing_to_relocate?=0 {
      description = "Whether developer is willing to relocate"
    }

    text[] required_skills {
      description = "Array of skills required by the opportunity"
    }

    text experience_level_required {
      description = "Experience level required by opportunity: beginner, intermediate, advanced, expert, any"
    }

    text[] category {
      description = "Array of opportunity categories"
    }

    text opportunity_location? {
      description = "Location of the opportunity"
    }

    bool remote_eligible?=0 {
      description = "Whether opportunity allows remote participation"
    }

    timestamp deadline? {
      description = "Opportunity deadline"
    }
  }

  stack {
    // Initialize score and reasons array
    var $score {
      value = 0
      description = "Total match score (0-100)"
    }

    var $reasons {
      value = []
      description = "Array of reasons explaining the match"
    }

    // ============================================
    // SKILL MATCHING (40% weight)
    // ============================================
    var $matched_skills {
      value = $input.developer_skills|intersect:$input.required_skills
      description = "Skills that match between developer and opportunity"
    }

    var $matched_skills_count {
      value = $matched_skills|count
      description = "Number of matched skills"
    }

    var $required_skills_count {
      value = $input.required_skills|count
      description = "Total required skills count"
    }

    var $skill_score {
      value = 0
      description = "Skill matching score component"
    }

    conditional {
      if ($required_skills_count > 0) {
        var.update $skill_score {
          value = (($matched_skills_count / $required_skills_count) * 100) * 0.4
        }

        array.push $reasons {
          value = "Matches " ~ $matched_skills_count ~ "/" ~ $required_skills_count ~ " required skills (" ~ ($matched_skills|join:", ") ~ ")"
        }
      }
      else {
        // No skills required, give full points
        var.update $skill_score {
          value = 100 * 0.4
        }

        array.push $reasons {
          value = "No specific skills required"
        }
      }
    }

    math.add $score {
      value = $skill_score
    }

    // ============================================
    // EXPERIENCE LEVEL MATCHING (30% weight)
    // ============================================
    // Experience level hierarchy: beginner=1, intermediate=2, advanced=3, expert=4
    var $experience_levels {
      value = {
        beginner: 1,
        intermediate: 2,
        advanced: 3,
        expert: 4,
        any: 0
      }
      description = "Experience level numeric values"
    }

    var $developer_exp_value {
      value = $experience_levels|get:$input.developer_experience_level:1
      description = "Numeric value for developer experience"
    }

    var $required_exp_value {
      value = $experience_levels|get:$input.experience_level_required:0
      description = "Numeric value for required experience"
    }

    var $experience_score {
      value = 0
      description = "Experience matching score component"
    }

    conditional {
      if ($required_exp_value == 0) {
        // "any" experience level - full points
        var.update $experience_score {
          value = 100 * 0.3
        }

        array.push $reasons {
          value = "Open to all experience levels"
        }
      }
      elseif ($developer_exp_value >= $required_exp_value) {
        // Developer meets or exceeds requirement
        var.update $experience_score {
          value = 100 * 0.3
        }

        conditional {
          if ($developer_exp_value > $required_exp_value) {
            array.push $reasons {
              value = "Experience level exceeds requirement (" ~ ($input.developer_experience_level|capitalize) ~ " > " ~ ($input.experience_level_required|capitalize) ~ ")"
            }
          }
          else {
            array.push $reasons {
              value = "Experience level is a perfect fit (" ~ ($input.developer_experience_level|capitalize) ~ ")"
            }
          }
        }
      }
      else {
        // Developer below requirement - partial credit
        var.update $experience_score {
          value = 50 * 0.3
        }

        array.push $reasons {
          value = "Experience level below requirement (" ~ ($input.developer_experience_level|capitalize) ~ " < " ~ ($input.experience_level_required|capitalize) ~ ")"
        }
      }
    }

    math.add $score {
      value = $experience_score
    }

    // ============================================
    // INTEREST ALIGNMENT (20% weight)
    // ============================================
    var $matched_interests {
      value = $input.developer_interests|intersect:$input.category
      description = "Interests that match opportunity categories"
    }

    var $matched_interests_count {
      value = $matched_interests|count
      description = "Number of matched interests"
    }

    var $category_count {
      value = $input.category|count
      description = "Total opportunity categories count"
    }

    var $interest_score {
      value = 0
      description = "Interest alignment score component"
    }

    conditional {
      if ($category_count > 0) {
        var.update $interest_score {
          value = (($matched_interests_count / $category_count) * 100) * 0.2
        }

        conditional {
          if ($matched_interests_count > 0) {
            array.push $reasons {
              value = "Aligns with " ~ $matched_interests_count ~ "/" ~ $category_count ~ " interests (" ~ ($matched_interests|join:", ") ~ ")"
            }
          }
          else {
            array.push $reasons {
              value = "No matching interests in categories"
            }
          }
        }
      }
      else {
        // No categories defined, give full points
        var.update $interest_score {
          value = 100 * 0.2
        }

        array.push $reasons {
          value = "No specific categories defined"
        }
      }
    }

    math.add $score {
      value = $interest_score
    }

    // ============================================
    // LOCATION PREFERENCE (10% weight)
    // ============================================
    var $location_score {
      value = 0
      description = "Location matching score component"
    }

    conditional {
      if ($input.remote_eligible == true) {
        // Remote eligible - full points
        var.update $location_score {
          value = 100 * 0.1
        }

        array.push $reasons {
          value = "Remote eligible - accessible from anywhere"
        }
      }
      elseif ($input.developer_willing_to_relocate == true) {
        // Developer willing to relocate - full points
        var.update $location_score {
          value = 100 * 0.1
        }

        array.push $reasons {
          value = "You are willing to relocate"
        }
      }
      elseif ($input.developer_location != null && $input.opportunity_location != null) {
        // Check if locations match (case-insensitive partial match)
        var $dev_location_lower {
          value = $input.developer_location|to_lower
        }

        var $opp_location_lower {
          value = $input.opportunity_location|to_lower
        }

        conditional {
          if ($dev_location_lower|icontains:$opp_location_lower || $opp_location_lower|icontains:$dev_location_lower) {
            var.update $location_score {
              value = 100 * 0.1
            }

            array.push $reasons {
              value = "Location matches (" ~ $input.opportunity_location ~ ")"
            }
          }
          else {
            var.update $location_score {
              value = 50 * 0.1
            }

            array.push $reasons {
              value = "Location may require relocation (" ~ $input.opportunity_location ~ ")"
            }
          }
        }
      }
      else {
        // No location info - give partial credit
        var.update $location_score {
          value = 75 * 0.1
        }

        array.push $reasons {
          value = "Location details not specified"
        }
      }
    }

    math.add $score {
      value = $location_score
    }

    // ============================================
    // DEADLINE PROXIMITY BONUS (+5% if < 3 days)
    // ============================================
    conditional {
      if ($input.deadline != null) {
        var $now_timestamp {
          value = "now"|to_ms
        }

        var $deadline_timestamp {
          value = $input.deadline
        }

        var $days_until_deadline {
          value = (($deadline_timestamp - $now_timestamp) / 86400000)
          description = "Days until deadline"
        }

        conditional {
          if ($days_until_deadline > 0 && $days_until_deadline < 3) {
            math.add $score {
              value = 5
            }

            array.push $reasons {
              value = "Deadline approaching - apply soon! (" ~ ($days_until_deadline|round:1) ~ " days left)"
            }
          }
          elseif ($days_until_deadline <= 0) {
            array.push $reasons {
              value = "Deadline has passed"
            }
          }
        }
      }
    }

    // Cap score at 100
    var $final_score {
      value = ($score > 100) ? 100 : (($score < 0) ? 0 : $score)
      description = "Final capped score"
    }
  }

  response = {
    score: ($final_score|round:2),
    reasons: $reasons
  }
}
