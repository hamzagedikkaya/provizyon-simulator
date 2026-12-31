# Run with bin/ci. The GitHub workflow runs the same checks.
CI.run do
  step "Setup", "bin/setup --skip-server"
  step "Style", "bin/rubocop"
  step "Security: code", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
  step "Security: gems", "bin/bundler-audit"
  step "Security: importmap", "bin/importmap audit"
  step "Translations", "bundle exec i18n-tasks missing && bundle exec i18n-tasks unused"
  step "N+1 queries", "bundle exec eager_eye app lib"
  step "Specs", "bundle exec rspec"
end
