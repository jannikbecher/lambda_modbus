defmodule LambdaModbus.AddressTest do
  use ExUnit.Case, async: true

  alias LambdaModbus.Address

  describe "build/3" do
    test "general ambient register" do
      assert Address.build(:general, 0, 2) == 2
    end

    test "general e-manager register" do
      assert Address.build(:general, 1, 2) == 102
    end

    test "heat pump 1 flow temp" do
      assert Address.build(:heatpump, 0, 4) == 1004
    end

    test "heat pump 2 flow temp (from protocol example)" do
      # Example from doc: HP "Heizen+WW S" subindex 1, number 04 = 1104
      assert Address.build(:heatpump, 1, 4) == 1104
    end

    test "boiler 1 operating state" do
      assert Address.build(:boiler, 0, 1) == 2001
    end

    test "buffer 2 high temp" do
      assert Address.build(:buffer, 1, 2) == 3102
    end

    test "solar 1 collector temp" do
      assert Address.build(:solar, 0, 2) == 4002
    end

    test "heating circuit 3 flow temp" do
      assert Address.build(:circuit, 2, 2) == 5202
    end

    test "heating circuit 5 (poolkreis) operating state" do
      assert Address.build(:circuit, 4, 1) == 5401
    end

    test "register number 50 (permanent setting)" do
      assert Address.build(:boiler, 0, 50) == 2050
    end
  end

  describe "parse/1" do
    test "parses back correctly" do
      assert Address.parse(1104) == {:heatpump, 1, 4}
      assert Address.parse(5202) == {:circuit, 2, 2}
      assert Address.parse(2) == {:general, 0, 2}
      assert Address.parse(102) == {:general, 1, 2}
    end

    test "roundtrip" do
      for mod <- [:general, :heatpump, :boiler, :buffer, :solar, :circuit],
          sub <- 0..4,
          num <- [0, 1, 4, 13, 50, 51] do
        addr = Address.build(mod, sub, num)
        assert Address.parse(addr) == {mod, sub, num}
      end
    end
  end
end
