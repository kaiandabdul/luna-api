// Seeds the database with sample opportunities for demo purposes. Includes hackathons, jobs, grants, scholarships, and learning resources.
function "data/seed_opportunities" {
  input {
    // If true, deletes all existing opportunities before seeding
    bool clear_existing?
  }

  stack {
    // Number of opportunities seeded
    var $seeded_count {
      value = 0
    }
  
    // Clear existing if requested
    conditional {
      if ($input.clear_existing) {
        db.query opportunities {
          return = {type: "list"}
        } as $existing_opps
      
        foreach ($existing_opps) {
          each as $opp {
            db.del opportunities {
              field_name = "id"
              field_value = $opp.id
            }
          }
        }
      
        debug.log {
          value = "Cleared " ~ ($existing_opps|count) ~ " existing opportunities"
        }
      }
    }
  
    // Pre-compute deadline timestamps (expressions don't work inside object literals)
    var $deadline_3_days {
      value = "now"|transform_timestamp:"+3 days"
    }
  
    var $deadline_5_days {
      value = "now"|transform_timestamp:"+5 days"
    }
  
    var $deadline_7_days {
      value = "now"|transform_timestamp:"+7 days"
    }
  
    var $deadline_10_days {
      value = "now"|transform_timestamp:"+10 days"
    }
  
    var $deadline_14_days {
      value = "now"|transform_timestamp:"+14 days"
    }
  
    var $deadline_20_days {
      value = "now"|transform_timestamp:"+20 days"
    }
  
    var $deadline_21_days {
      value = "now"|transform_timestamp:"+21 days"
    }
  
    var $deadline_30_days {
      value = "now"|transform_timestamp:"+30 days"
    }
  
    var $deadline_40_days {
      value = "now"|transform_timestamp:"+40 days"
    }
  
    var $deadline_50_days {
      value = "now"|transform_timestamp:"+50 days"
    }
  
    var $deadline_60_days {
      value = "now"|transform_timestamp:"+60 days"
    }
  
    // Sample Opportunities Data - Initialize empty list
    var $sample_opportunities {
      value = []
    }
  
    // HACKATHONS (6)
    array.push $sample_opportunities {
      value = {
        title                    : "AI Builders Hackathon 2025"
        type                     : "hackathon"
        description              : "Build innovative AI-powered applications in 48 hours. Teams of up to 4 people will compete to create the most impactful AI solution. Prizes include cash, mentorship, and potential investment opportunities."
        required_skills          : ["Python", "AI/ML", "TensorFlow", "PyTorch"]
        experience_level_required: "intermediate"
        category                 : ["AI", "Machine Learning", "Backend"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_7_days
        prize_pool               : 10000
        application_url          : "https://example.com/ai-hackathon"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Web3 DeFi Challenge"
        type                     : "hackathon"
        description              : "Create decentralized finance applications using blockchain technology. Build the future of finance with smart contracts and Web3 tools."
        required_skills          : ["Solidity", "Web3.js", "React", "Ethereum"]
        experience_level_required: "advanced"
        category                 : ["Web3", "DeFi", "Blockchain", "Frontend"]
        location                 : "San Francisco, CA"
        remote_eligible          : true
        deadline                 : $deadline_14_days
        prize_pool               : 25000
        application_url          : "https://example.com/web3-defi"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Beginner Friendly Code Jam"
        type                     : "hackathon"
        description              : "Perfect for first-time hackers! Build anything you want with mentorship support. Learn, collaborate, and have fun building your first project."
        required_skills          : ["JavaScript", "HTML", "CSS"]
        experience_level_required: "beginner"
        category                 : ["Web Development", "Frontend", "Learning"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_5_days
        prize_pool               : 2500
        application_url          : "https://example.com/beginner-jam"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Climate Tech Innovation Sprint"
        type                     : "hackathon"
        description              : "Build technology solutions to address climate change. Focus areas include carbon tracking, sustainable energy, and environmental monitoring."
        required_skills          : ["Python", "Data Science", "React", "Node.js"]
        experience_level_required: "intermediate"
        category                 : ["Climate Tech", "Sustainability", "Backend", "Data Science"]
        location                 : "New York, NY"
        remote_eligible          : true
        deadline                 : $deadline_10_days
        prize_pool               : 15000
        application_url          : "https://example.com/climate-hack"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Healthcare AI Challenge"
        type                     : "hackathon"
        description              : "Develop AI solutions for healthcare. Improve diagnosis, patient care, and medical research through innovative technology."
        required_skills          : ["Python", "AI/ML", "Healthcare APIs", "Data Analysis"]
        experience_level_required: "advanced"
        category                 : ["Healthcare", "AI", "Data Science"]
        location                 : "Boston, MA"
        remote_eligible          : false
        deadline                 : $deadline_20_days
        prize_pool               : 50000
        application_url          : "https://example.com/healthcare-ai"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Mobile App Madness"
        type                     : "hackathon"
        description              : "Create the next viral mobile app! Build iOS or Android applications that solve real-world problems. Swift, Kotlin, or React Native welcome."
        required_skills          : ["React Native", "Swift", "Kotlin", "Mobile Development"]
        experience_level_required: "intermediate"
        category                 : ["Mobile", "iOS", "Android", "Frontend"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_3_days
        prize_pool               : 7500
        application_url          : "https://example.com/mobile-madness"
        source                   : "manual"
      }
    }
  
    // JOBS (6)
    array.push $sample_opportunities {
      value = {
        title                    : "Senior Backend Engineer - Remote"
        type                     : "job"
        description              : "Join our growing team to build scalable backend systems. Work with microservices, databases, and cloud infrastructure. Competitive salary and equity."
        required_skills          : ["TypeScript", "Node.js", "PostgreSQL", "AWS"]
        experience_level_required: "advanced"
        category                 : ["Backend", "Cloud", "DevOps"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_30_days
        prize_pool               : null
        application_url          : "https://example.com/jobs/backend-senior"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Junior Frontend Developer"
        type                     : "job"
        description              : "Great opportunity for junior developers to grow! Work on React applications with mentorship from senior engineers. Learn best practices in a supportive environment."
        required_skills          : ["React", "JavaScript", "CSS", "HTML"]
        experience_level_required: "beginner"
        category                 : ["Frontend", "Web Development"]
        location                 : "Austin, TX"
        remote_eligible          : true
        deadline                 : $deadline_14_days
        prize_pool               : null
        application_url          : "https://example.com/jobs/junior-frontend"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Full Stack Developer - Fintech"
        type                     : "job"
        description              : "Build the future of financial technology. Work on payment systems, trading platforms, and financial APIs. Experience with finance a plus."
        required_skills          : ["Python", "React", "PostgreSQL", "Docker"]
        experience_level_required: "intermediate"
        category                 : ["Full Stack", "Fintech", "Backend", "Frontend"]
        location                 : "New York, NY"
        remote_eligible          : false
        deadline                 : $deadline_21_days
        prize_pool               : null
        application_url          : "https://example.com/jobs/fullstack-fintech"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Machine Learning Engineer"
        type                     : "job"
        description              : "Design and deploy ML models at scale. Work on recommendation systems, NLP, and computer vision projects. Join an AI-first company."
        required_skills          : ["Python", "TensorFlow", "PyTorch", "MLOps", "AWS"]
        experience_level_required: "expert"
        category                 : ["AI", "Machine Learning", "Backend", "Data Science"]
        location                 : "Seattle, WA"
        remote_eligible          : true
        deadline                 : $deadline_30_days
        prize_pool               : null
        application_url          : "https://example.com/jobs/ml-engineer"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "DevOps Engineer - Startup"
        type                     : "job"
        description              : "Own our infrastructure from day one. Set up CI/CD pipelines, manage Kubernetes clusters, and ensure 99.9% uptime. High impact role."
        required_skills          : ["Kubernetes", "Docker", "Terraform", "AWS", "CI/CD"]
        experience_level_required: "intermediate"
        category                 : ["DevOps", "Cloud", "Infrastructure"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_14_days
        prize_pool               : null
        application_url          : "https://example.com/jobs/devops-startup"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "iOS Developer - Health App"
        type                     : "job"
        description              : "Build a health and wellness iOS app used by millions. Work with HealthKit, SwiftUI, and modern iOS development practices."
        required_skills          : ["Swift", "SwiftUI", "iOS", "HealthKit"]
        experience_level_required: "intermediate"
        category                 : ["Mobile", "iOS", "Healthcare"]
        location                 : "San Francisco, CA"
        remote_eligible          : false
        deadline                 : $deadline_21_days
        prize_pool               : null
        application_url          : "https://example.com/jobs/ios-health"
        source                   : "manual"
      }
    }
  
    // GRANTS (4)
    array.push $sample_opportunities {
      value = {
        title                    : "Open Source Developer Grant"
        type                     : "grant"
        description              : "Funding for developers contributing to open source projects. Up to $10,000 for 3-6 month projects. Focus on developer tools and infrastructure."
        required_skills          : ["Open Source", "Git", "Documentation"]
        experience_level_required: "any"
        category                 : ["Open Source", "Developer Tools"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_30_days
        prize_pool               : 10000
        application_url          : "https://example.com/grants/opensource"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "AI Research Grant"
        type                     : "grant"
        description              : "Support for AI researchers working on safety, alignment, and beneficial AI. Includes funding, compute credits, and mentorship."
        required_skills          : ["AI/ML", "Research", "Python", "Academic Writing"]
        experience_level_required: "advanced"
        category                 : ["AI", "Research", "Machine Learning"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_60_days
        prize_pool               : 50000
        application_url          : "https://example.com/grants/ai-research"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Women in Tech Initiative Grant"
        type                     : "grant"
        description              : "Supporting women-led tech projects and startups. Provides funding, mentorship, and networking opportunities."
        required_skills          : []
        experience_level_required: "any"
        category                 : ["Diversity", "Entrepreneurship", "Startups"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_40_days
        prize_pool               : 25000
        application_url          : "https://example.com/grants/women-tech"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Climate Tech Accelerator Grant"
        type                     : "grant"
        description              : "Accelerator program for climate-focused startups. Includes $100K funding, mentorship, and demo day with investors."
        required_skills          : ["Entrepreneurship", "Climate Tech"]
        experience_level_required: "intermediate"
        category                 : ["Climate Tech", "Startups", "Sustainability"]
        location                 : "San Francisco, CA"
        remote_eligible          : true
        deadline                 : $deadline_50_days
        prize_pool               : 100000
        application_url          : "https://example.com/grants/climate-accelerator"
        source                   : "manual"
      }
    }
  
    // SCHOLARSHIPS (4)
    array.push $sample_opportunities {
      value = {
        title                    : "Google Developer Scholarship"
        type                     : "scholarship"
        description              : "Full scholarship for developers to learn advanced web development, Android, and cloud technologies through Udacity nanodegree programs."
        required_skills          : ["JavaScript", "Programming Basics"]
        experience_level_required: "beginner"
        category                 : ["Learning", "Web Development", "Mobile"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_21_days
        prize_pool               : 5000
        application_url          : "https://example.com/scholarships/google-dev"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "AWS Cloud Practitioner Scholarship"
        type                     : "scholarship"
        description              : "Learn cloud computing with AWS. Covers training, certification exam, and career support. Perfect for those transitioning to cloud roles."
        required_skills          : ["Linux Basics", "Networking Basics"]
        experience_level_required: "beginner"
        category                 : ["Cloud", "AWS", "DevOps", "Learning"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_30_days
        prize_pool               : 2000
        application_url          : "https://example.com/scholarships/aws-cloud"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Blockchain Developer Bootcamp Scholarship"
        type                     : "scholarship"
        description              : "Full scholarship for 12-week blockchain bootcamp. Learn Solidity, smart contracts, and Web3 development from industry experts."
        required_skills          : ["JavaScript", "Web Development"]
        experience_level_required: "intermediate"
        category                 : ["Blockchain", "Web3", "Learning"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_14_days
        prize_pool               : 8000
        application_url          : "https://example.com/scholarships/blockchain-bootcamp"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Data Science Career Scholarship"
        type                     : "scholarship"
        description              : "Comprehensive data science program scholarship. Covers Python, statistics, ML, and job placement support."
        required_skills          : ["Math", "Statistics Basics", "Python"]
        experience_level_required: "beginner"
        category                 : ["Data Science", "Machine Learning", "Learning"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_40_days
        prize_pool               : 12000
        application_url          : "https://example.com/scholarships/data-science"
        source                   : "manual"
      }
    }
  
    // LEARNING RESOURCES (4)
    array.push $sample_opportunities {
      value = {
        title                    : "Free React Masterclass"
        type                     : "learning_resource"
        description              : "Comprehensive React course covering hooks, context, Redux, and advanced patterns. Build 5 real-world projects. Certificate included."
        required_skills          : ["JavaScript", "HTML", "CSS"]
        experience_level_required: "beginner"
        category                 : ["Frontend", "React", "Learning", "Web Development"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : null
        prize_pool               : null
        application_url          : "https://example.com/learn/react-masterclass"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "System Design Interview Prep"
        type                     : "learning_resource"
        description              : "Prepare for system design interviews at top tech companies. Learn distributed systems, databases, and scalability patterns."
        required_skills          : ["Backend Development", "Databases"]
        experience_level_required: "intermediate"
        category                 : ["System Design", "Backend", "Interview Prep", "Learning"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : null
        prize_pool               : null
        application_url          : "https://example.com/learn/system-design"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Kubernetes from Zero to Hero"
        type                     : "learning_resource"
        description              : "Learn Kubernetes from scratch. Covers pods, deployments, services, and production best practices. Hands-on labs included."
        required_skills          : ["Docker", "Linux", "Command Line"]
        experience_level_required: "intermediate"
        category                 : ["DevOps", "Kubernetes", "Cloud", "Learning"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : null
        prize_pool               : null
        application_url          : "https://example.com/learn/kubernetes"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "AI/ML Engineering Bootcamp"
        type                     : "learning_resource"
        description              : "Intensive bootcamp covering machine learning fundamentals, deep learning, and MLOps. Build a portfolio of AI projects."
        required_skills          : ["Python", "Math", "Statistics"]
        experience_level_required: "intermediate"
        category                 : ["AI", "Machine Learning", "Data Science", "Learning"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_60_days
        prize_pool               : null
        application_url          : "https://example.com/learn/ai-ml-bootcamp"
        source                   : "manual"
      }
    }
  
    // COMPETITIONS (4)
    array.push $sample_opportunities {
      value = {
        title                    : "Kaggle Machine Learning Competition"
        type                     : "competition"
        description              : "Predict customer churn using machine learning. Top solutions win prizes and recognition from industry leaders."
        required_skills          : ["Python", "Machine Learning", "Data Analysis", "Pandas"]
        experience_level_required: "intermediate"
        category                 : ["Data Science", "Machine Learning", "AI"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_30_days
        prize_pool               : 30000
        application_url          : "https://example.com/competitions/kaggle-churn"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "LeetCode Weekly Contest"
        type                     : "competition"
        description              : "Weekly algorithmic programming contest. Solve 4 problems in 90 minutes. Great practice for technical interviews."
        required_skills          : ["Algorithms", "Data Structures", "Problem Solving"]
        experience_level_required: "any"
        category                 : ["Algorithms", "Interview Prep", "Competitive Programming"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_7_days
        prize_pool               : 500
        application_url          : "https://example.com/competitions/leetcode-weekly"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "CTF Security Challenge"
        type                     : "competition"
        description              : "Capture the flag cybersecurity competition. Test your hacking skills ethically across web, crypto, and reverse engineering challenges."
        required_skills          : ["Security", "Linux", "Python", "Web Security"]
        experience_level_required: "intermediate"
        category                 : ["Security", "Cybersecurity", "CTF"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_14_days
        prize_pool               : 5000
        application_url          : "https://example.com/competitions/ctf-security"
        source                   : "manual"
      }
    }
  
    array.push $sample_opportunities {
      value = {
        title                    : "Game Development Jam"
        type                     : "competition"
        description              : "Create a game in 72 hours based on a theme. Solo or team entries welcome. Unity, Unreal, or any engine allowed."
        required_skills          : ["Unity", "Unreal", "Game Development", "C#"]
        experience_level_required: "any"
        category                 : ["Game Development", "Creative", "Design"]
        location                 : "Remote"
        remote_eligible          : true
        deadline                 : $deadline_10_days
        prize_pool               : 3000
        application_url          : "https://example.com/competitions/game-jam"
        source                   : "manual"
      }
    }
  
    // Insert each opportunity
    foreach ($sample_opportunities) {
      each as $opp {
        try_catch {
          try {
            db.add opportunities {
              data = {
                title                    : $opp.title
                type                     : $opp.type
                description              : $opp.description
                required_skills          : $opp.required_skills
                experience_level_required: $opp.experience_level_required
                category                 : $opp.category
                location                 : $opp.location
                remote_eligible          : $opp.remote_eligible
                deadline                 : $opp.deadline
                prize_pool               : $opp.prize_pool
                application_url          : $opp.application_url
                source                   : $opp.source
                view_count               : 0
                application_count        : 0
                created_at               : "now"
                updated_at               : "now"
              }
            } as $new_opp
          
            math.add $seeded_count {
              value = 1
            }
          }
        
          catch {
            debug.log {
              value = "Failed to seed: " ~ $opp.title ~ " - " ~ $error.message
            }
          }
        }
      }
    }
  
    debug.log {
      value = "Seeded " ~ $seeded_count ~ " opportunities"
    }
  }

  response = {
    success     : true
    seeded_count: $seeded_count
    message     : "Successfully seeded " ~ $seeded_count ~ " sample opportunities"
  }
}