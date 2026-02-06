defmodule LambdaModbus.Registers.Boiler do
  @moduledoc """
  Register definitions for the Boiler (DHW) module (Index = 2).
  Supports up to 5 boiler instances (subindex 0-4).
  """

  alias LambdaModbus.Address

  def addr(boiler, number), do: Address.build(:boiler, boiler, number)

  @doc "Error number (RO, INT16)"
  def error_number(b \\ 0), do: addr(b, 0)

  @doc """
  Operating state (RO, UINT16)

  - 0 = STBY
  - 1 = DHW
  - 2 = LEGIO
  - 3 = SUMMER
  - 4 = FROST
  - 5 = HOLIDAY
  - 6 = PRIO-STOP
  - 7 = ERROR
  - 8 = OFF
  - 9 = PROMPT-DHW
  - 10 = TRAILING-STOP
  - 11 = TEMP-LOCK
  - 12 = STBY-FROST
  """
  def operating_state(b \\ 0), do: addr(b, 1)

  @doc "Actual temperature boiler high sensor (RO, INT16, 0.1°C)"
  def actual_high_temp(b \\ 0), do: addr(b, 2)

  @doc "Actual temperature boiler low sensor (RO, INT16, 0.1°C)"
  def actual_low_temp(b \\ 0), do: addr(b, 3)

  @doc "Setting: Maximum boiler temperature (RW, INT16, 0.1°C, range 25.0-65.0°C)"
  def set_max_temp(b \\ 0), do: addr(b, 50)
end

defmodule LambdaModbus.Registers.Buffer do
  @moduledoc """
  Register definitions for the Buffer module (Index = 3).
  Supports up to 5 buffer instances (subindex 0-4).
  """

  alias LambdaModbus.Address

  def addr(buffer, number), do: Address.build(:buffer, buffer, number)

  @doc "Error number (RO, INT16)"
  def error_number(b \\ 0), do: addr(b, 0)

  @doc """
  Operating state (RO, UINT16)

  - 0 = STBY
  - 1 = HEATING
  - 2 = COOLING
  - 3 = SUMMER
  - 4 = FROST
  - 5 = HOLIDAY
  - 6 = PRIO-STOP
  - 7 = ERROR
  - 8 = OFF
  - 9 = STBY-FROST
  """
  def operating_state(b \\ 0), do: addr(b, 1)

  @doc "Actual temperature buffer high sensor (RO, INT16, 0.1°C)"
  def actual_high_temp(b \\ 0), do: addr(b, 2)

  @doc "Actual temperature buffer low sensor (RO, INT16, 0.1°C)"
  def actual_low_temp(b \\ 0), do: addr(b, 3)

  @doc "Modbus buffer temp high - set via modbus (RW, INT16, 0.1°C, range 0-90°C)"
  def modbus_buffer_temp_high(b \\ 0), do: addr(b, 4)

  @doc """
  Request type (RW, INT16)

  - -1 = INVALID REQUEST (deactivate immediately)
  - 0 = NO REQUEST
  - 1 = FLOW PUMP CIRCULATION (= NO_REQUEST for buffer)
  - 2 = CENTRAL HEATING
  - 3 = CENTRAL COOLING
  """
  def request_type(b \\ 0), do: addr(b, 5)

  @doc "Request flow line temp setpoint (RW, INT16, 0.1°C, range 0.0-65.0°C)"
  def request_flow_temp(b \\ 0), do: addr(b, 6)

  @doc "Request return line temp setpoint (RW, INT16, 0.1°C, range 0.0-60.0°C)"
  def request_return_temp(b \\ 0), do: addr(b, 7)

  @doc "Request heat sink temp diff setpoint (RW, INT16, 0.1K, range 0.0-35.0K)"
  def request_temp_diff(b \\ 0), do: addr(b, 8)

  @doc "Modbus request heating capacity (RW, INT16, 0.1kW, range 0.0-25.5kW)"
  def request_heating_capacity(b \\ 0), do: addr(b, 9)

  @doc "Setting: Maximum buffer temperature (RW, INT16, 0.1°C, range 25.0-65.0°C)"
  def set_max_temp(b \\ 0), do: addr(b, 50)
end

defmodule LambdaModbus.Registers.Solar do
  @moduledoc """
  Register definitions for the Solar module (Index = 4).
  Supports up to 2 solar instances (subindex 0-1).
  """

  alias LambdaModbus.Address

  def addr(solar, number), do: Address.build(:solar, solar, number)

  @doc "Error number (RO, INT16)"
  def error_number(s \\ 0), do: addr(s, 0)

  @doc """
  Operating state (RO, UINT16)

  - 0 = STBY
  - 1 = HEATING
  - 2 = ERROR
  - 3 = OFF
  """
  def operating_state(s \\ 0), do: addr(s, 1)

  @doc "Actual collector temperature (RO, INT16, 0.1°C)"
  def collector_temp(s \\ 0), do: addr(s, 2)

  @doc "Actual buffer 1 temperature (RO, INT16, 0.1°C)"
  def buffer_1_temp(s \\ 0), do: addr(s, 3)

  @doc "Actual buffer 2 temperature (RO, INT16, 0.1°C)"
  def buffer_2_temp(s \\ 0), do: addr(s, 4)

  @doc "Setting: Maximum buffer temperature (RW, INT16, 0.1°C, range 25.0-90.0°C)"
  def set_max_buffer_temp(s \\ 0), do: addr(s, 50)

  @doc "Setting: Buffer changeover temperature (RW, INT16, 0.1°C, range 25.0-90.0°C)"
  def set_buffer_changeover_temp(s \\ 0), do: addr(s, 51)
end

defmodule LambdaModbus.Registers.HeatingCircuit do
  @moduledoc """
  Register definitions for the Heating Circuit module (Index = 5).
  Supports up to 12 circuit instances (subindex 0-11).
  """

  alias LambdaModbus.Address

  def addr(circuit, number), do: Address.build(:circuit, circuit, number)

  @doc "Error number (RO, INT16)"
  def error_number(c \\ 0), do: addr(c, 0)

  @doc """
  Operating state (RO, UINT16)

  - 0 = HEATING
  - 1 = ECO
  - 2 = COOLING
  - 3 = FLOORDRY
  - 4 = FROST
  - 5 = MAX-TEMP
  - 6 = ERROR
  - 7 = SERVICE
  - 8 = HOLIDAY
  - 9 = CH-SUMMER
  - 10 = CC-WINTER
  - 11 = PRIO-STOP
  - 12 = OFF
  - 13 = RELEASE-OFF
  - 14 = TIME-OFF
  - 15 = STBY
  - 16 = STBY-HEATING
  - 17 = STBY-ECO
  - 18 = STBY-COOLING
  - 19 = STBY-FROST
  - 20 = STBY-FLOORDRY
  """
  def operating_state(c \\ 0), do: addr(c, 1)

  @doc "Actual flow line temperature (RO, INT16, 0.1°C)"
  def flow_line_temp(c \\ 0), do: addr(c, 2)

  @doc "Actual return line temperature (RO, INT16, 0.1°C)"
  def return_line_temp(c \\ 0), do: addr(c, 3)

  @doc "Actual room device temperature (RW, INT16, 0.1°C, range -29.9 to 99.9°C)"
  def room_device_temp(c \\ 0), do: addr(c, 4)

  @doc "Setpoint flow line temperature (RW, INT16, 0.1°C, range 15.0-65.0°C)"
  def setpoint_flow_temp(c \\ 0), do: addr(c, 5)

  @doc """
  Operating mode (RW, INT16)

  - 0 = OFF (RW)
  - 1 = MANUAL (R only)
  - 2 = AUTOMATIK (RW)
  - 3 = AUTO-HEATING (RW)
  - 4 = AUTO-COOLING (RW)
  - 5 = FROST (RW)
  - 6 = SUMMER (RW)
  - 7 = FLOOR-DRY (R only)
  """
  def operating_mode(c \\ 0), do: addr(c, 6)

  @doc "Setting: Flow line temp setpoint offset (RW, INT16, 0.1°C, range -10.0K to 10.0K)"
  def set_flow_temp_offset(c \\ 0), do: addr(c, 50)

  @doc "Setting: Heating mode room setpoint temperature (RW, INT16, 0.1°C, range 15.0-40.0°C)"
  def set_room_heating_temp(c \\ 0), do: addr(c, 51)

  @doc "Setting: Cooling mode room setpoint temperature (RW, INT16, 0.1°C, range 15.0-40.0°C)"
  def set_room_cooling_temp(c \\ 0), do: addr(c, 52)
end
