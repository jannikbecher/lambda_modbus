defmodule LambdaModbus.Registers.General do
  @moduledoc """
  Register definitions for the General module (Index = 0).

  Contains two fixed sub-modules:
  - **Ambient** (Subindex 0): Outdoor temperature data
  - **E-Manager** (Subindex 1): Energy manager / PV surplus data
  """

  alias LambdaModbus.Address

  # ── Ambient (Subindex 0) ──

  @doc "Error number (RO, INT16, 0 = No Error)"
  def ambient_error, do: Address.build(:general, 0, 0)

  @doc """
  Operating state (RO, UINT16)

  - 0 = OFF
  - 1 = AUTOMATIK
  - 2 = MANUAL
  - 3 = ERROR
  """
  def ambient_operating_state, do: Address.build(:general, 0, 1)

  @doc "Actual ambient temperature (RW, INT16, 0.1°C, range -50.0 to 80.0°C)"
  def ambient_actual_temp, do: Address.build(:general, 0, 2)

  @doc "Average ambient temperature 1h (RO, INT16, 0.1°C)"
  def ambient_average_temp_1h, do: Address.build(:general, 0, 3)

  @doc "Calculated ambient temperature for heat distribution (RO, INT16, 0.1°C)"
  def ambient_calculated_temp, do: Address.build(:general, 0, 4)

  # ── E-Manager (Subindex 1) ──

  @doc "Error number (RO, INT16, 0 = No Error)"
  def emanager_error, do: Address.build(:general, 1, 0)

  @doc """
  Operating state (RO, UINT16)

  - 0 = OFF
  - 1 = AUTOMATIK
  - 2 = MANUAL
  - 3 = ERROR
  - 4 = OFFLINE
  """
  def emanager_operating_state, do: Address.build(:general, 1, 1)

  @doc """
  Actual power - input or excess (RW, UINT16 or INT16, Watts).

  Depending on E-Manager settings:
  - UINT16 (0 to 65535W) for input power
  - INT16 (-32768W to 32767W) for excess power (negative = grid import)
  """
  def emanager_actual_power, do: Address.build(:general, 1, 2)

  @doc "Actual power consumption of all heat pumps (RO, INT16, Watts)"
  def emanager_power_consumption, do: Address.build(:general, 1, 3)

  @doc "Power consumption setpoint sum for all heat pumps (RO, INT16, Watts)"
  def emanager_power_setpoint, do: Address.build(:general, 1, 4)
end
