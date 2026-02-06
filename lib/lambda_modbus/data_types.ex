defmodule LambdaModbus.DataTypes do
  @moduledoc """
  Data type conversion helpers for Lambda Modbus register values.

  Lambda uses:
  - INT16: Signed 16-bit integer (most values)
  - UINT16: Unsigned 16-bit integer (states, enums)
  - INT32: Signed 32-bit integer stored as 2 consecutive registers (energy statistics)

  Temperature values use 0.1°C or 0.01°C scaling depending on module.
  """

  @doc "Read a raw register value as UINT16 (0-65535)."
  @spec uint16(integer()) :: non_neg_integer()
  def uint16(value) when is_integer(value), do: Bitwise.band(value, 0xFFFF)

  @doc "Read a raw register value as INT16 (-32768 to 32767)."
  @spec int16(integer()) :: integer()
  def int16(value) when is_integer(value) do
    <<signed::signed-16>> = <<Bitwise.band(value, 0xFFFF)::unsigned-16>>
    signed
  end

  @doc """
  Read two consecutive registers as INT32.
  Register order: [high_word, low_word].
  """
  @spec int32(integer(), integer()) :: integer()
  def int32(high_word, low_word) do
    <<signed::signed-32>> = <<Bitwise.band(high_word, 0xFFFF)::unsigned-16,
                              Bitwise.band(low_word, 0xFFFF)::unsigned-16>>
    signed
  end

  @doc "Encode an INT16 value to an unsigned register value."
  @spec encode_int16(integer()) :: non_neg_integer()
  def encode_int16(value) when value >= -32768 and value <= 32767 do
    <<unsigned::unsigned-16>> = <<value::signed-16>>
    unsigned
  end

  @doc """
  Scale a raw register value by a factor.

      iex> LambdaModbus.DataTypes.scale(253, 0.1)
      25.3
  """
  @spec scale(number(), number()) :: float()
  def scale(raw, factor), do: raw * factor

  @doc """
  Unscale a real-world value to a raw register value.

      iex> LambdaModbus.DataTypes.unscale(25.3, 0.1)
      253
  """
  @spec unscale(number(), number()) :: integer()
  def unscale(value, factor), do: round(value / factor)

  @doc """
  Convert a heat pump temperature (0.01°C scale) to degrees.

      iex> LambdaModbus.DataTypes.hp_temp(3520)
      35.2
  """
  @spec hp_temp(integer()) :: float()
  def hp_temp(raw), do: scale(int16(raw), 0.01)

  @doc """
  Convert a standard temperature (0.1°C scale) to degrees.

      iex> LambdaModbus.DataTypes.temp(253)
      25.3
  """
  @spec temp(integer()) :: float()
  def temp(raw), do: scale(int16(raw), 0.1)

  @doc "Convert degrees to raw value at 0.1°C scale for writing."
  @spec encode_temp(number()) :: integer()
  def encode_temp(degrees), do: encode_int16(round(degrees * 10))

  @doc "Convert degrees to raw value at 0.01°C scale for writing."
  @spec encode_hp_temp(number()) :: integer()
  def encode_hp_temp(degrees), do: encode_int16(round(degrees * 100))
end
