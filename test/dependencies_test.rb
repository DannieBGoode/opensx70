require_relative "test_helper"
require "bundler"

# Value: protects=Gemfile.lock resolves gems at or above their security-patched versions;
# fails_when=a lockfile regeneration or downgrade brings back a vulnerable version;
# why_new=no test reads Gemfile.lock; seam=none;
# no_claim=it checks only the gems listed here, not every advisory
class DependenciesTest < Minitest::Test
  # First patched release for each gem with a past Dependabot alert.
  PATCHED_VERSIONS = {
    # GHSA advisories against addressable <= 2.9.2 (URI parsing, template ReDoS).
    "addressable" => "2.10.0"
  }.freeze

  def locked_specs
    lockfile = Bundler::LockfileParser.new(File.read(File.join(ROOT, "Gemfile.lock")))
    lockfile.specs.to_h { |spec| [spec.name, spec.version] }
  end

  def test_locked_gems_are_at_or_above_their_patched_versions
    specs = locked_specs
    PATCHED_VERSIONS.each do |name, patched|
      locked = specs.fetch(name) { flunk "#{name} is missing from Gemfile.lock" }
      assert_operator locked, :>=, Gem::Version.new(patched),
                      "#{name} #{locked} is vulnerable; update to #{patched} or later"
    end
  end
end
