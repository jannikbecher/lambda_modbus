defmodule LambdaModbus.Registers.HeatPump do
  @moduledoc """
  Register definitions for the Heat Pump module (Index = 1).

  Supports up to 3 heat pump instances (subindex 0-2).

  ## Data Points

  Numbers 00-13: Read-only operational data
  Numbers 14-18: Read-write request registers (require password unlock)
  Numbers 19: Read-only relay state
  Numbers 20-23: Read-only statistics (INT32 = 2 registers each)
  """

  alias LambdaModbus.Address

  @doc "Build a heat pump register address. `hp` is the heat pump instance (0-2)."
  def addr(hp, number), do: Address.build(:heatpump, hp, number)

  # ── Read-Only Operational Data ──

  @doc """
  Error state (RO, UINT16)

  - 0 = NONE
  - 1 = MESSAGE
  - 2 = WARNING
  - 3 = ALARM
  - 4 = FAULT
  """
  def error_state(hp \\ 0), do: addr(hp, 0)

  @doc "Error number (RO, INT16) - scrolls through active error numbers 1-99"
  def error_number(hp \\ 0), do: addr(hp, 1)

  @doc """
  Heat pump state (RO, UINT16)

  - 0 = INIT
  - 1 = REFERENCE
  - 2 = RESTART-BLOCK
  - 3 = READY
  - 4 = START PUMPS
  - 5 = START COMPRESSOR
  - 6 = PRE-REGULATION
  - 7 = REGULATION
  - 9 = COOLING
  - 10 = DEFROSTING
  - 20 = STOPPING
  - 30 = FAULT-LOCK
  - 31 = ALARM-BLOCK
  - 40 = ERROR-RESET
  """
  def hp_state(hp \\ 0), do: addr(hp, 2)

  @doc """
  Operating state (RO, UINT16)

  - 0 = STBY
  - 1 = CH (Central Heating)
  - 2 = DHW (Domestic Hot Water)
  - 3 = CC (Central Cooling)
  - 4 = CIRCULATE
  - 5 = DEFROST
  - 6 = OFF
  - 7 = FROST
  - 8 = STBY-FROST
  - 10 = SUMMER
  - 11 = HOLIDAY
  - 12 = ERROR
  - 13 = WARNING
  - 14 = INFO-MESSAGE
  - 15 = TIME-BLOCK
  - 16 = RELEASE-BLOCK
  - 17 = MINTEMP-BLOCK
  - 18 = FIRMWARE-DOWNLOAD
  """
  def operating_state(hp \\ 0), do: addr(hp, 3)

  @doc "Flow line temperature (RO, INT16, 0.01°C)"
  def flow_temp(hp \\ 0), do: addr(hp, 4)

  @doc "Return line temperature (RO, INT16, 0.01°C)"
  def return_temp(hp \\ 0), do: addr(hp, 5)

  @doc "Volume flow heat sink (RO, INT16, 0.01 l/min)"
  def volume_flow_sink(hp \\ 0), do: addr(hp, 6)

  @doc "Energy source inlet temperature (RO, INT16, 0.01°C)"
  def eq_inlet_temp(hp \\ 0), do: addr(hp, 7)

  @doc "Energy source outlet temperature (RO, INT16, 0.01°C)"
  def eq_outlet_temp(hp \\ 0), do: addr(hp, 8)

  @doc "Volume flow energy source (RO, INT16, 0.01 l/min)"
  def volume_flow_source(hp \\ 0), do: addr(hp, 9)

  @doc "Compressor unit rating (RO, UINT16, 0.01%)"
  def compressor_rating(hp \\ 0), do: addr(hp, 10)

  @doc "Actual heating capacity (RO, INT16, 0.1 kW)"
  def heating_capacity(hp \\ 0), do: addr(hp, 11)

  @doc "Frequency inverter actual power consumption (RO, INT16, Watts)"
  def fi_power_consumption(hp \\ 0), do: addr(hp, 12)

  @doc "COP - Coefficient of Performance (RO, INT16, 0.01)"
  def cop(hp \\ 0), do: addr(hp, 13)

  # ── Read-Write Request Registers ──

  @doc "Password register to release modbus request registers (RW, UINT16, max 10 retries)"
  def request_release_password(hp \\ 0), do: addr(hp, 14)

  @doc """
  Request type (RW, INT16)

  - 0 = NO REQUEST
  - 1 = FLOW PUMP CIRCULATION
  - 2 = CENTRAL HEATING
  - 3 = CENTRAL COOLING
  - 4 = DOMESTIC HOT WATER
  """
  def request_type(hp \\ 0), do: addr(hp, 15)

  @doc "Requested flow line temperature (RW, INT16, 0.1°C, range 0.0-70.0°C)"
  def request_flow_temp(hp \\ 0), do: addr(hp, 16)

  @doc "Requested return line temperature (RW, INT16, 0.1°C, range 0.0-65.0°C)"
  def request_return_temp(hp \\ 0), do: addr(hp, 17)

  @doc "Requested heat sink temp difference (RW, INT16, 0.1K, range 0.0-35.0K)"
  def request_temp_diff(hp \\ 0), do: addr(hp, 18)

  # ── Read-Only ──

  @doc "Relay state for 2nd heating stage (RO, INT16, 0/1)"
  def relay_2nd_stage(hp \\ 0), do: addr(hp, 19)

  @doc """
  Accumulated electrical energy consumption since last reset (RO, INT32 = 2 registers, Wh).
  Read registers 20 and 21.
  """
  def statistic_energy_consumed(hp \\ 0), do: addr(hp, 20)

  @doc """
  Accumulated thermal energy output since last reset (RO, INT32 = 2 registers, Wh).
  Read registers 22 and 23.
  """
  def statistic_energy_output(hp \\ 0), do: addr(hp, 22)
end
