# frozen_string_literal: true

require_relative "test_helper"

# Every feasible forced combination appears in the output, whatever the seed (fixed in engine 0.2.0).
class ForcedPropertyTest < Minitest::Test
  cover "Lattice.generate"

  def schema(params, forced)
    constraints = forced.map do |f|
      { "type" => "forced", "assignments" => f.map { |k, v| { "parameter" => k, "value" => v } } }
    end
    { "parameters" => params, "constraints" => constraints }
  end

  def assert_all_forced(data, forced, seed)
    rows = Lattice.generate(data, seed: seed).scenarios
    forced.each do |f|
      assert rows.any? { |r| f.all? { |k, v| r[k] == v } }, "seed #{seed}: forced #{f} missing"
    end
  end

  def test_the_reported_model_at_the_seeds_that_dropped_a_row
    params = { "p0" => %w[v0 v1 v2 v3], "p1" => %w[v0 v1], "p2" => %w[v0 v1 v2 v3],
               "p3" => %w[v0 v1 v2], "p4" => %w[v0 v1 v2 v3] }
    forced = [{ "p3" => "v1", "p4" => "v3", "p0" => "v2", "p2" => "v3" }, { "p2" => "v1", "p0" => "v3", "p1" => "v0" },
              { "p0" => "v0", "p3" => "v2", "p4" => "v1" },
              { "p4" => "v1", "p3" => "v2", "p2" => "v0", "p0" => "v3", "p1" => "v1" }]
    [7, 13, 23, 24].each { |seed| assert_all_forced(schema(params, forced), forced, seed) }
  end

  def test_random_models_and_seeds
    rng = Random.new(9359)
    25.times do
      n = rng.rand(3..6)
      params = (0...n).to_h { |i| ["p#{i}", (0...rng.rand(2..4)).map { |j| "v#{j}" }] }
      forced = Array.new(rng.rand(1..4)) do
        params.keys.sample(rng.rand(2..n), random: rng).to_h { |k| [k, params[k].sample(random: rng)] }
      end
      20.times { |seed| assert_all_forced(schema(params, forced), forced, seed) }
    end
  end
end
