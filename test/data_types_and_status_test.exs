defmodule LambdaModbus.DataTypesTest do
  use ExUnit.Case, async: true

  alias LambdaModbus.DataTypes

  describe "int16/1" do
    test "positive values" do
      assert DataTypes.int16(0) == 0
      assert DataTypes.int16(100) == 100
      assert DataTypes.int16(32767) == 32767
    end

    test "negative values" do
      assert DataTypes.int16(65535) == -1
      assert DataTypes.int16(65436) == -100
      assert DataTypes.int16(32768) == -32768
    end
  end

  describe "int32/2" do
    test "positive value" do
      assert DataTypes.int32(0, 1000) == 1000
    end

    test "large positive value" do
      assert DataTypes.int32(1, 0) == 65536
    end

    test "negative value" do
      assert DataTypes.int32(0xFFFF, 0xFFFF) == -1
    end
  end

  describe "temp/1" do
    test "converts 0.1°C scale" do
      assert DataTypes.temp(253) == 25.3
      assert DataTypes.temp(0) == 0.0
    end

    test "negative temperature" do
      raw = DataTypes.encode_int16(-50)
      assert DataTypes.temp(raw) == -5.0
    end
  end

  describe "hp_temp/1" do
    test "converts 0.01°C scale" do
      assert DataTypes.hp_temp(3520) == 35.2
      assert DataTypes.hp_temp(2500) == 25.0
    end
  end

  describe "encode_temp/1" do
    test "encodes temperature to 0.1°C" do
      assert DataTypes.encode_temp(25.3) == 253
      assert DataTypes.encode_temp(0.0) == 0
    end

    test "encodes negative temperature" do
      raw = DataTypes.encode_temp(-5.0)
      assert DataTypes.int16(raw) == -50
    end
  end

  describe "scale/2 and unscale/2" do
    test "scale" do
      assert DataTypes.scale(500, 0.01) == 5.0
    end

    test "unscale" do
      assert DataTypes.unscale(5.0, 0.01) == 500
    end
  end
end

defmodule LambdaModbus.StatusTest do
  use ExUnit.Case, async: true

  alias LambdaModbus.Status

  test "decode heat pump states" do
    assert Status.decode_hp_state(3) == :ready
    assert Status.decode_hp_state(7) == :regulation
    assert Status.decode_hp_state(10) == :defrosting
    assert Status.decode_hp_state(30) == :fault_lock
    assert Status.decode_hp_state(999) == :unknown
  end

  test "decode heat pump operating states" do
    assert Status.decode_hp_operating_state(0) == :stby
    assert Status.decode_hp_operating_state(1) == :ch
    assert Status.decode_hp_operating_state(2) == :dhw
    assert Status.decode_hp_operating_state(5) == :defrost
  end

  test "decode boiler states" do
    assert Status.decode_boiler_state(1) == :dhw
    assert Status.decode_boiler_state(2) == :legio
    assert Status.decode_boiler_state(8) == :off
  end

  test "decode circuit states" do
    assert Status.decode_circuit_state(0) == :heating
    assert Status.decode_circuit_state(2) == :cooling
    assert Status.decode_circuit_state(12) == :off
  end

  test "decode and encode circuit modes" do
    assert Status.decode_circuit_mode(0) == :off
    assert Status.decode_circuit_mode(2) == :automatik
    assert {:ok, 2} = Status.encode_circuit_mode(:automatik)
    assert {:ok, 0} = Status.encode_circuit_mode(:off)
    assert {:error, :unknown_mode} = Status.encode_circuit_mode(:bogus)
  end

  test "circuit mode writability" do
    assert Status.circuit_mode_writable?(0) == true   # OFF
    assert Status.circuit_mode_writable?(2) == true   # AUTOMATIK
    assert Status.circuit_mode_writable?(1) == false  # MANUAL (read only)
    assert Status.circuit_mode_writable?(7) == false  # FLOOR-DRY (read only)
  end

  test "encode hp request types" do
    assert {:ok, 2} = Status.encode_hp_request_type(:central_heating)
    assert {:ok, 4} = Status.encode_hp_request_type(:domestic_hot_water)
    assert {:error, :unknown_type} = Status.encode_hp_request_type(:bogus)
  end
end
