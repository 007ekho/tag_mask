output "tagged_objects" {
  description = "Assignment key => objects carrying the tag."
  value       = module.tag_associations.tagged_objects
}

output "masking_policy_fqns" {
  value = module.masking_policies.fully_qualified_names
}