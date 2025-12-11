// MCP Server for Luna Developer Opportunity Aggregator
// Exposes AI tools for searching, matching, and managing developer opportunities.
// AI tools for the Developer Opportunity Aggregator API - search hackathons, jobs, grants, and get personalized matches.
mcp_server "Luna Opportunities" {
  canonical = "luna-opportunities"
  instructions = "This MCP server provides tools for AI agents to help developers find and match with opportunities. Always try to get or create a developer profile first to enable personalized matching."
  tags = ["opportunities", "developers", "matching", "jobs", "hackathons"]
  tools = [
    {name: "search_opportunities"}
    {name: "get_developer_profile"}
    {name: "register_developer"}
    {name: "get_matched_opportunities"}
    {name: "track_developer_action"}
  ]
}