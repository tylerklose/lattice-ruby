# frozen_string_literal: true

require_relative "test_helper"

# meta.valid_count: the rows valid under the constraints, and whether a run is
# exhaustive. Mirrors the Python package's tests/test_valid_count.py.
class ValidCountTest < Minitest::Test
  cover "Lattice::Formatters*"
  cover "Lattice::IPOG*"

  include FixtureHelpers

  def run_fixture(name, strength: nil)
    model = Lattice::Parser.load_model(fixture_path(name))
    [model, Lattice::IPOG.generate_covering_array(model, strength: strength, seed: 42)]
  end

  def meta(name, strength: nil)
    model, result = run_fixture(name, strength: strength)
    JSON.parse(Lattice::Formatters.format_json(model, result, seed: 42))["meta"]
  end

  def test_conditional_na_counts_only_where_the_parameter_does_not_apply
    meta = meta("bend_calculator.yaml")
    assert_equal 2400, meta["exhaustive_count"]
    # offset 5*6*4 + saddle3 2*6*4 + saddle4 5*6*4*3 + kick 5*6
    assert_equal 120 + 48 + 360 + 30, meta["valid_count"]
    assert_equal false, meta["exhaustive"]
    assert_equal format("%.1fx", 558.0 / meta["test_count"]), meta["reduction"]
  end

  def test_a_run_with_every_valid_row_says_it_is_exhaustive
    meta = meta("bend_calculator.yaml", strength: 4)
    assert_equal 558, meta["test_count"]
    assert_equal true, meta["exhaustive"]
    assert_equal "1x", meta["reduction"]
  end

  def test_unconstrained_models_count_every_combination
    meta = meta("simple.json")
    assert_equal meta["exhaustive_count"], meta["valid_count"]
  end

  def test_headline_names_the_valid_count
    model, result = run_fixture("bend_calculator.yaml")
    headline = Lattice::Formatters.render_output(model, result, output_format: "summary", seed: 42).lines.first.chomp
    assert_equal "Lattice — #{result.rows.length} scenarios (from 558 valid of 2,400 possible)", headline
  end

  def test_too_many_to_count_falls_back_to_exhaustive_count
    model, result = run_fixture("simple.json")
    unknown = result.with(valid_count: nil)
    meta = JSON.parse(Lattice::Formatters.format_json(model, unknown, seed: 42))["meta"]
    assert_nil meta["valid_count"]
    assert_nil meta["exhaustive"]
    assert_equal JSON.parse(Lattice::Formatters.format_json(model, result, seed: 42))["meta"]["reduction"], meta["reduction"]
  end
end
