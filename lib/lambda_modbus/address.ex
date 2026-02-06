defmodule LambdaModbus.Address do
  @moduledoc """
  Lambda Wärmepumpen Modbus register address builder.

  Lambda uses a structured 4-digit register address:

      X _ _ _  ->  Index     (module type)
      _ X _ _  ->  Subindex  (module instance number)
      _ _ X X  ->  Number    (data point)

  ## Module Types (Index)

  | Index | Module Type     |
  |-------|----------------|
  | 0     | General        |
  | 1     | Heat pump      |
  | 2     | Boiler (DHW)   |
  | 3     | Buffer         |
  | 4     | Solar          |
  | 5     | Heating circuit|

  ## Subindex

  The subindex is determined by the order of same-type modules configured
  in the Lambda controller. The first module of a type gets subindex 0,
  the second gets 1, etc.

  Exception: General modules have a fixed subindex (0 = Ambient, 1 = E-Manager).

  ## Number

  Data points 00-49 that are writable require periodic refresh (timeout 5min).
  Data points 50+ can be written once and are stored permanently.

  ## Examples

      # Heat pump 1, flow temperature (number 04)
      LambdaModbus.Address.build(:heatpump, 0, 4)   # => 1004

      # Heating circuit 3, room temperature (number 04)
      LambdaModbus.Address.build(:circuit, 2, 4)     # => 5204

      # General ambient, actual temperature (number 02)
      LambdaModbus.Address.build(:general, 0, 2)     # => 2
  """

  @type module_type :: :general | :heatpump | :boiler | :buffer | :solar | :circuit
  @type subindex :: 0..9
  @type data_point :: 0..99

  @module_indices %{
    general: 0,
    heatpump: 1,
    boiler: 2,
    buffer: 3,
    solar: 4,
    circuit: 5
  }

  @doc """
  Build a register address from module type, subindex, and data point number.

  ## Parameters

  - `module_type` - One of `:general`, `:heatpump`, `:boiler`, `:buffer`, `:solar`, `:circuit`
  - `subindex` - Module instance number (0-9)
  - `number` - Data point number (0-99)

  ## Returns

  Integer register address.
  """
  @spec build(module_type(), subindex(), data_point()) :: non_neg_integer()
  def build(module_type, subindex, number)
      when is_atom(module_type) and subindex in 0..9 and number in 0..99 do
    index = Map.fetch!(@module_indices, module_type)
    index * 1000 + subindex * 100 + number
  end

  @doc """
  Parse a register address back into {module_type, subindex, number}.
  """
  @spec parse(non_neg_integer()) :: {module_type(), subindex(), data_point()}
  def parse(address) when is_integer(address) and address >= 0 do
    index = div(address, 1000)
    remainder = rem(address, 1000)
    subindex = div(remainder, 100)
    number = rem(remainder, 100)

    module_type =
      @module_indices
      |> Enum.find(fn {_k, v} -> v == index end)
      |> elem(0)

    {module_type, subindex, number}
  end

  @doc "Returns the index value for a module type."
  @spec index(module_type()) :: 0..5
  def index(module_type), do: Map.fetch!(@module_indices, module_type)

  @doc "Returns the map of all module type to index mappings."
  def module_indices, do: @module_indices
end
