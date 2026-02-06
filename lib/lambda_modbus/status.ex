defmodule LambdaModbus.Status do
  @moduledoc """
  Decodes Lambda Wärmepumpen operating states and error states for all module types.
  """

  # ── General Ambient ──

  @ambient_states %{
    0 => :off,
    1 => :automatik,
    2 => :manual,
    3 => :error
  }

  # ── General E-Manager ──

  @emanager_states %{
    0 => :off,
    1 => :automatik,
    2 => :manual,
    3 => :error,
    4 => :offline
  }

  # ── Heat Pump Error State ──

  @hp_error_states %{
    0 => :none,
    1 => :message,
    2 => :warning,
    3 => :alarm,
    4 => :fault
  }

  # ── Heat Pump State ──

  @hp_states %{
    0 => :init,
    1 => :reference,
    2 => :restart_block,
    3 => :ready,
    4 => :start_pumps,
    5 => :start_compressor,
    6 => :pre_regulation,
    7 => :regulation,
    9 => :cooling,
    10 => :defrosting,
    20 => :stopping,
    30 => :fault_lock,
    31 => :alarm_block,
    40 => :error_reset
  }

  # ── Heat Pump Operating State ──

  @hp_operating_states %{
    0 => :stby,
    1 => :ch,
    2 => :dhw,
    3 => :cc,
    4 => :circulate,
    5 => :defrost,
    6 => :off,
    7 => :frost,
    8 => :stby_frost,
    10 => :summer,
    11 => :holiday,
    12 => :error,
    13 => :warning,
    14 => :info_message,
    15 => :time_block,
    16 => :release_block,
    17 => :mintemp_block,
    18 => :firmware_download
  }

  # ── Heat Pump Request Types ──

  @hp_request_types %{
    0 => :no_request,
    1 => :flow_pump_circulation,
    2 => :central_heating,
    3 => :central_cooling,
    4 => :domestic_hot_water
  }

  # ── Boiler Operating State ──

  @boiler_states %{
    0 => :stby,
    1 => :dhw,
    2 => :legio,
    3 => :summer,
    4 => :frost,
    5 => :holiday,
    6 => :prio_stop,
    7 => :error,
    8 => :off,
    9 => :prompt_dhw,
    10 => :trailing_stop,
    11 => :temp_lock,
    12 => :stby_frost
  }

  # ── Buffer Operating State ──

  @buffer_states %{
    0 => :stby,
    1 => :heating,
    2 => :cooling,
    3 => :summer,
    4 => :frost,
    5 => :holiday,
    6 => :prio_stop,
    7 => :error,
    8 => :off,
    9 => :stby_frost
  }

  # ── Buffer Request Types ──

  @buffer_request_types %{
    -1 => :invalid_request,
    0 => :no_request,
    1 => :flow_pump_circulation,
    2 => :central_heating,
    3 => :central_cooling
  }

  # ── Solar Operating State ──

  @solar_states %{
    0 => :stby,
    1 => :heating,
    2 => :error,
    3 => :off
  }

  # ── Heating Circuit Operating State ──

  @circuit_states %{
    0 => :heating,
    1 => :eco,
    2 => :cooling,
    3 => :floordry,
    4 => :frost,
    5 => :max_temp,
    6 => :error,
    7 => :service,
    8 => :holiday,
    9 => :ch_summer,
    10 => :cc_winter,
    11 => :prio_stop,
    12 => :off,
    13 => :release_off,
    14 => :time_off,
    15 => :stby,
    16 => :stby_heating,
    17 => :stby_eco,
    18 => :stby_cooling,
    19 => :stby_frost,
    20 => :stby_floordry
  }

  # ── Heating Circuit Operating Mode ──

  @circuit_modes %{
    0 => :off,
    1 => :manual,
    2 => :automatik,
    3 => :auto_heating,
    4 => :auto_cooling,
    5 => :frost,
    6 => :summer,
    7 => :floor_dry
  }

  @circuit_writable_modes [0, 2, 3, 4, 5, 6]

  # ── Public API ──

  def decode_ambient_state(v), do: Map.get(@ambient_states, v, :unknown)
  def decode_emanager_state(v), do: Map.get(@emanager_states, v, :unknown)
  def decode_hp_error_state(v), do: Map.get(@hp_error_states, v, :unknown)
  def decode_hp_state(v), do: Map.get(@hp_states, v, :unknown)
  def decode_hp_operating_state(v), do: Map.get(@hp_operating_states, v, :unknown)
  def decode_hp_request_type(v), do: Map.get(@hp_request_types, v, :unknown)
  def decode_boiler_state(v), do: Map.get(@boiler_states, v, :unknown)
  def decode_buffer_state(v), do: Map.get(@buffer_states, v, :unknown)
  def decode_buffer_request_type(v), do: Map.get(@buffer_request_types, v, :unknown)
  def decode_solar_state(v), do: Map.get(@solar_states, v, :unknown)
  def decode_circuit_state(v), do: Map.get(@circuit_states, v, :unknown)
  def decode_circuit_mode(v), do: Map.get(@circuit_modes, v, :unknown)

  @doc "Returns true if the circuit operating mode value is writable."
  def circuit_mode_writable?(mode_value), do: mode_value in @circuit_writable_modes

  @doc "Encode a circuit operating mode atom back to its integer value."
  def encode_circuit_mode(mode_atom) do
    case Enum.find(@circuit_modes, fn {_k, v} -> v == mode_atom end) do
      {k, _v} -> {:ok, k}
      nil -> {:error, :unknown_mode}
    end
  end

  @doc "Encode a heat pump request type atom back to its integer value."
  def encode_hp_request_type(type_atom) do
    case Enum.find(@hp_request_types, fn {_k, v} -> v == type_atom end) do
      {k, _v} -> {:ok, k}
      nil -> {:error, :unknown_type}
    end
  end

  @doc "Encode a buffer request type atom back to its integer value."
  def encode_buffer_request_type_val(type_atom) do
    case Enum.find(@buffer_request_types, fn {_k, v} -> v == type_atom end) do
      {k, _v} -> {:ok, k}
      nil -> {:error, :unknown_type}
    end
  end
end
