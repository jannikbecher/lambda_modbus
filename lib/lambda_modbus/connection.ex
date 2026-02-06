defmodule LambdaModbus.Connection do
  @moduledoc """
  GenServer managing the Modbus connection to a Lambda Wärmepumpen controller.

  Supports both **Modbus TCP** and **Modbus RTU** transports.

  ## Lambda Protocol Notes

  - The controller acts as **Server (Slave)** only
  - Read: Function code 0x03 (read multiple holding registers)
  - Write: Function code 0x10 (write multiple holding registers)
  - Communication timeout: 1 minute (connection must be kept alive)
  - TCP: Unit ID 1, Port 502, up to 16 masters, **do NOT reconnect per request**
  - RTU: 9600 baud, 8N1, 120Ω termination resistors required

  ## Writable Data Point Rules

  - Numbers 00-49: Must be refreshed periodically (5 min timeout, else default value)
  - Numbers 50+: Written once, stored permanently

  ## Usage (TCP)

      {:ok, conn} = LambdaModbus.Connection.start_link(
        transport: :tcp,
        ip: {192, 168, 0, 47},
        port: 502
      )

  ## Usage (RTU)

      {:ok, conn} = LambdaModbus.Connection.start_link(
        transport: :rtu,
        tty: "/dev/ttyUSB0",
        slave_id: 1
      )
  """

  use GenServer

  alias LambdaModbus.DataTypes
  alias LambdaModbus.Status
  alias LambdaModbus.Registers.{General, HeatPump, Boiler, Buffer, Solar, HeatingCircuit}

  @default_slave_id 1

  # ── Public API ──

  @doc """
  Start the connection GenServer.

  ## Common Options

  - `:transport` - `:tcp` or `:rtu` (required)
  - `:slave_id` - Unit/slave ID (default: 1)
  - `:name` - Optional GenServer name

  ## TCP Options

  - `:ip` - IP address tuple, e.g. `{192, 168, 0, 47}` (required)
  - `:port` - TCP port (default: 502)
  - `:timeout` - Response timeout in ms (default: 5000)

  ## RTU Options

  - `:tty` - Serial port path, e.g. "/dev/ttyUSB0" (required)
  - `:timeout` - Response timeout in ms (default: 3000)
  """
  def start_link(opts) do
    name = Keyword.get(opts, :name)
    gen_opts = if name, do: [name: name], else: []
    GenServer.start_link(__MODULE__, opts, gen_opts)
  end

  def stop(pid), do: GenServer.stop(pid)

  # ── Raw Register Access ──

  @doc """
  Read one or more holding registers (FC 0x03).
  Returns `{:ok, [values]}` or `{:error, reason}`.
  """
  def read_registers(pid, address, count \\ 1) do
    GenServer.call(pid, {:read, address, count})
  end

  @doc """
  Write one or more holding registers (FC 0x10).
  Returns `:ok` or `{:error, reason}`.
  """
  def write_registers(pid, address, values) when is_list(values) do
    GenServer.call(pid, {:write, address, values})
  end

  @doc "Write a single holding register."
  def write_register(pid, address, value) do
    write_registers(pid, address, [value])
  end

  # ── General Ambient ──

  @doc "Read ambient operating state."
  def read_ambient_state(pid) do
    with {:ok, [raw]} <- read_registers(pid, General.ambient_operating_state()) do
      {:ok, Status.decode_ambient_state(DataTypes.uint16(raw))}
    end
  end

  @doc "Read actual ambient temperature (°C)."
  def read_ambient_temp(pid) do
    with {:ok, [raw]} <- read_registers(pid, General.ambient_actual_temp()) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  @doc "Read average ambient temperature 1h (°C)."
  def read_ambient_avg_temp_1h(pid) do
    with {:ok, [raw]} <- read_registers(pid, General.ambient_average_temp_1h()) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  @doc "Write ambient temperature (°C) when using Modbus as data source."
  def write_ambient_temp(pid, degrees) do
    write_register(pid, General.ambient_actual_temp(), DataTypes.encode_temp(degrees))
  end

  # ── General E-Manager ──

  @doc "Read E-Manager operating state."
  def read_emanager_state(pid) do
    with {:ok, [raw]} <- read_registers(pid, General.emanager_operating_state()) do
      {:ok, Status.decode_emanager_state(DataTypes.uint16(raw))}
    end
  end

  @doc "Read E-Manager actual power (Watts). Can be signed (excess) or unsigned (input)."
  def read_emanager_power(pid) do
    with {:ok, [raw]} <- read_registers(pid, General.emanager_actual_power()) do
      {:ok, DataTypes.int16(raw)}
    end
  end

  @doc "Read E-Manager actual power consumption of all heat pumps (Watts)."
  def read_emanager_consumption(pid) do
    with {:ok, [raw]} <- read_registers(pid, General.emanager_power_consumption()) do
      {:ok, DataTypes.int16(raw)}
    end
  end

  @doc "Write PV surplus / input power to E-Manager (Watts)."
  def write_emanager_power(pid, watts) do
    raw = if watts >= 0, do: watts, else: DataTypes.encode_int16(watts)
    write_register(pid, General.emanager_actual_power(), raw)
  end

  # ── Heat Pump ──

  @doc "Read heat pump error state (hp = 0-2)."
  def read_hp_error_state(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.error_state(hp)) do
      {:ok, Status.decode_hp_error_state(DataTypes.uint16(raw))}
    end
  end

  @doc "Read heat pump state (hp = 0-2)."
  def read_hp_state(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.hp_state(hp)) do
      {:ok, Status.decode_hp_state(DataTypes.uint16(raw))}
    end
  end

  @doc "Read heat pump operating state (hp = 0-2)."
  def read_hp_operating_state(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.operating_state(hp)) do
      {:ok, Status.decode_hp_operating_state(DataTypes.uint16(raw))}
    end
  end

  @doc "Read heat pump flow temperature (°C, 0.01 resolution)."
  def read_hp_flow_temp(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.flow_temp(hp)) do
      {:ok, DataTypes.hp_temp(raw)}
    end
  end

  @doc "Read heat pump return temperature (°C, 0.01 resolution)."
  def read_hp_return_temp(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.return_temp(hp)) do
      {:ok, DataTypes.hp_temp(raw)}
    end
  end

  @doc "Read energy source inlet temperature (°C, 0.01 resolution)."
  def read_hp_eq_inlet_temp(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.eq_inlet_temp(hp)) do
      {:ok, DataTypes.hp_temp(raw)}
    end
  end

  @doc "Read energy source outlet temperature (°C, 0.01 resolution)."
  def read_hp_eq_outlet_temp(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.eq_outlet_temp(hp)) do
      {:ok, DataTypes.hp_temp(raw)}
    end
  end

  @doc "Read volume flow heat sink (l/min, 0.01 resolution)."
  def read_hp_volume_flow_sink(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.volume_flow_sink(hp)) do
      {:ok, DataTypes.scale(DataTypes.int16(raw), 0.01)}
    end
  end

  @doc "Read volume flow energy source (l/min, 0.01 resolution)."
  def read_hp_volume_flow_source(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.volume_flow_source(hp)) do
      {:ok, DataTypes.scale(DataTypes.int16(raw), 0.01)}
    end
  end

  @doc "Read compressor rating (%, 0.01 resolution)."
  def read_hp_compressor_rating(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.compressor_rating(hp)) do
      {:ok, DataTypes.scale(DataTypes.uint16(raw), 0.01)}
    end
  end

  @doc "Read actual heating capacity (kW, 0.1 resolution)."
  def read_hp_heating_capacity(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.heating_capacity(hp)) do
      {:ok, DataTypes.scale(DataTypes.int16(raw), 0.1)}
    end
  end

  @doc "Read frequency inverter power consumption (Watts)."
  def read_hp_fi_power(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.fi_power_consumption(hp)) do
      {:ok, DataTypes.int16(raw)}
    end
  end

  @doc "Read COP (0.01 resolution)."
  def read_hp_cop(pid, hp \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatPump.cop(hp)) do
      {:ok, DataTypes.scale(DataTypes.int16(raw), 0.01)}
    end
  end

  @doc "Read accumulated electrical energy consumption (Wh, INT32)."
  def read_hp_energy_consumed(pid, hp \\ 0) do
    with {:ok, [hi, lo]} <- read_registers(pid, HeatPump.statistic_energy_consumed(hp), 2) do
      {:ok, DataTypes.int32(hi, lo)}
    end
  end

  @doc "Read accumulated thermal energy output (Wh, INT32)."
  def read_hp_energy_output(pid, hp \\ 0) do
    with {:ok, [hi, lo]} <- read_registers(pid, HeatPump.statistic_energy_output(hp), 2) do
      {:ok, DataTypes.int32(hi, lo)}
    end
  end

  @doc """
  Write the request release password to unlock request registers.
  Maximum 10 retries are possible.
  """
  def write_hp_request_password(pid, password, hp \\ 0) do
    write_register(pid, HeatPump.request_release_password(hp), password)
  end

  @doc """
  Write a heat pump request (type, flow temp, return temp, temp diff).
  Must unlock with password first.
  Must refresh within 5 minutes.
  """
  def write_hp_request(pid, hp \\ 0, opts) do
    type = Keyword.fetch!(opts, :type)
    flow_temp = Keyword.fetch!(opts, :flow_temp)
    return_temp = Keyword.fetch!(opts, :return_temp)
    temp_diff = Keyword.fetch!(opts, :temp_diff)

    {:ok, type_val} = Status.encode_hp_request_type(type)

    values = [
      DataTypes.encode_int16(type_val),
      DataTypes.encode_temp(flow_temp),
      DataTypes.encode_temp(return_temp),
      DataTypes.encode_int16(round(temp_diff * 10))
    ]

    write_registers(pid, HeatPump.request_type(hp), values)
  end

  @doc "Read a comprehensive heat pump snapshot."
  def read_hp_snapshot(pid, hp \\ 0) do
    # Read registers 00-13 in one batch (14 registers)
    with {:ok, values} <- read_registers(pid, HeatPump.error_state(hp), 14) do
      [err_state, err_num, state, op_state, flow, ret, vol_sink,
       eq_in, eq_out, vol_src, comp, heat_cap, fi_power, cop] = values

      {:ok,
       %{
         error_state: Status.decode_hp_error_state(DataTypes.uint16(err_state)),
         error_number: DataTypes.int16(err_num),
         hp_state: Status.decode_hp_state(DataTypes.uint16(state)),
         operating_state: Status.decode_hp_operating_state(DataTypes.uint16(op_state)),
         flow_temp_c: DataTypes.hp_temp(flow),
         return_temp_c: DataTypes.hp_temp(ret),
         volume_flow_sink_lmin: DataTypes.scale(DataTypes.int16(vol_sink), 0.01),
         eq_inlet_temp_c: DataTypes.hp_temp(eq_in),
         eq_outlet_temp_c: DataTypes.hp_temp(eq_out),
         volume_flow_source_lmin: DataTypes.scale(DataTypes.int16(vol_src), 0.01),
         compressor_rating_pct: DataTypes.scale(DataTypes.uint16(comp), 0.01),
         heating_capacity_kw: DataTypes.scale(DataTypes.int16(heat_cap), 0.1),
         fi_power_w: DataTypes.int16(fi_power),
         cop: DataTypes.scale(DataTypes.int16(cop), 0.01)
       }}
    end
  end

  # ── Boiler ──

  @doc "Read boiler operating state."
  def read_boiler_state(pid, boiler \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, Boiler.operating_state(boiler)) do
      {:ok, Status.decode_boiler_state(DataTypes.uint16(raw))}
    end
  end

  @doc "Read boiler high temperature (°C)."
  def read_boiler_high_temp(pid, boiler \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, Boiler.actual_high_temp(boiler)) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  @doc "Read boiler low temperature (°C)."
  def read_boiler_low_temp(pid, boiler \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, Boiler.actual_low_temp(boiler)) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  @doc "Set maximum boiler temperature (°C, range 25.0-65.0). Stored permanently."
  def set_boiler_max_temp(pid, degrees, boiler \\ 0) when degrees >= 25.0 and degrees <= 65.0 do
    write_register(pid, Boiler.set_max_temp(boiler), DataTypes.encode_temp(degrees))
  end

  # ── Buffer ──

  @doc "Read buffer operating state."
  def read_buffer_state(pid, buffer \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, Buffer.operating_state(buffer)) do
      {:ok, Status.decode_buffer_state(DataTypes.uint16(raw))}
    end
  end

  @doc "Read buffer high temperature (°C)."
  def read_buffer_high_temp(pid, buffer \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, Buffer.actual_high_temp(buffer)) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  @doc "Read buffer low temperature (°C)."
  def read_buffer_low_temp(pid, buffer \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, Buffer.actual_low_temp(buffer)) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  @doc "Write buffer temperature via Modbus (°C, range 0-90). Must refresh within 5 min."
  def write_buffer_temp(pid, degrees, buffer \\ 0) when degrees >= 0 and degrees <= 90 do
    write_register(pid, Buffer.modbus_buffer_temp_high(buffer), DataTypes.encode_temp(degrees))
  end

  @doc """
  Write a buffer request (type, flow temp, return temp, temp diff, optional capacity).
  Must refresh within 5 minutes.
  """
  def write_buffer_request(pid, buffer \\ 0, opts) do
    type = Keyword.fetch!(opts, :type)
    flow_temp = Keyword.fetch!(opts, :flow_temp)
    return_temp = Keyword.fetch!(opts, :return_temp)
    temp_diff = Keyword.fetch!(opts, :temp_diff)
    capacity = Keyword.get(opts, :capacity)

    {:ok, type_val} = Status.encode_buffer_request_type_val(type)

    values = [
      DataTypes.encode_int16(type_val),
      DataTypes.encode_temp(flow_temp),
      DataTypes.encode_temp(return_temp),
      DataTypes.encode_int16(round(temp_diff * 10))
    ]

    values =
      if capacity do
        values ++ [DataTypes.encode_int16(round(capacity * 10))]
      else
        values
      end

    write_registers(pid, Buffer.request_type(buffer), values)
  end

  @doc "Set maximum buffer temperature (°C, range 25.0-65.0). Stored permanently."
  def set_buffer_max_temp(pid, degrees, buffer \\ 0) when degrees >= 25.0 and degrees <= 65.0 do
    write_register(pid, Buffer.set_max_temp(buffer), DataTypes.encode_temp(degrees))
  end

  # ── Solar ──

  @doc "Read solar operating state."
  def read_solar_state(pid, solar \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, Solar.operating_state(solar)) do
      {:ok, Status.decode_solar_state(DataTypes.uint16(raw))}
    end
  end

  @doc "Read solar collector temperature (°C)."
  def read_solar_collector_temp(pid, solar \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, Solar.collector_temp(solar)) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  # ── Heating Circuit ──

  @doc "Read heating circuit operating state."
  def read_circuit_state(pid, circuit \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatingCircuit.operating_state(circuit)) do
      {:ok, Status.decode_circuit_state(DataTypes.uint16(raw))}
    end
  end

  @doc "Read heating circuit flow line temperature (°C)."
  def read_circuit_flow_temp(pid, circuit \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatingCircuit.flow_line_temp(circuit)) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  @doc "Read heating circuit return line temperature (°C)."
  def read_circuit_return_temp(pid, circuit \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatingCircuit.return_line_temp(circuit)) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  @doc "Read room device temperature (°C)."
  def read_circuit_room_temp(pid, circuit \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatingCircuit.room_device_temp(circuit)) do
      {:ok, DataTypes.temp(raw)}
    end
  end

  @doc "Write room temperature from Modbus source (°C). Must refresh within 5 min."
  def write_circuit_room_temp(pid, degrees, circuit \\ 0) do
    write_register(pid, HeatingCircuit.room_device_temp(circuit), DataTypes.encode_temp(degrees))
  end

  @doc "Write flow line setpoint temperature (°C, range 15.0-65.0). Must refresh within 5 min."
  def write_circuit_flow_setpoint(pid, degrees, circuit \\ 0) when degrees >= 15.0 and degrees <= 65.0 do
    write_register(pid, HeatingCircuit.setpoint_flow_temp(circuit), DataTypes.encode_temp(degrees))
  end

  @doc "Read current operating mode of heating circuit."
  def read_circuit_mode(pid, circuit \\ 0) do
    with {:ok, [raw]} <- read_registers(pid, HeatingCircuit.operating_mode(circuit)) do
      {:ok, Status.decode_circuit_mode(DataTypes.int16(raw))}
    end
  end

  @doc """
  Set operating mode of heating circuit.
  Writable modes: :off, :automatik, :auto_heating, :auto_cooling, :frost, :summer
  """
  def write_circuit_mode(pid, mode_atom, circuit \\ 0) do
    with {:ok, val} <- Status.encode_circuit_mode(mode_atom) do
      if Status.circuit_mode_writable?(val) do
        write_register(pid, HeatingCircuit.operating_mode(circuit), DataTypes.encode_int16(val))
      else
        {:error, :mode_not_writable}
      end
    end
  end

  @doc "Set flow line temp offset (K, range -10.0 to 10.0). Stored permanently."
  def set_circuit_flow_offset(pid, offset_k, circuit \\ 0) when offset_k >= -10.0 and offset_k <= 10.0 do
    write_register(pid, HeatingCircuit.set_flow_temp_offset(circuit), DataTypes.encode_temp(offset_k))
  end

  @doc "Set heating room setpoint temperature (°C, range 15.0-40.0). Stored permanently."
  def set_circuit_room_heating_temp(pid, degrees, circuit \\ 0) when degrees >= 15.0 and degrees <= 40.0 do
    write_register(pid, HeatingCircuit.set_room_heating_temp(circuit), DataTypes.encode_temp(degrees))
  end

  @doc "Set cooling room setpoint temperature (°C, range 15.0-40.0). Stored permanently."
  def set_circuit_room_cooling_temp(pid, degrees, circuit \\ 0) when degrees >= 15.0 and degrees <= 40.0 do
    write_register(pid, HeatingCircuit.set_room_cooling_temp(circuit), DataTypes.encode_temp(degrees))
  end

  # ── GenServer Implementation ──

  @impl true
  def init(opts) do
    transport = Keyword.fetch!(opts, :transport)
    slave_id = Keyword.get(opts, :slave_id, @default_slave_id)

    case transport do
      :tcp -> init_tcp(opts, slave_id)
      :rtu -> init_rtu(opts, slave_id)
    end
  end

  defp init_tcp(opts, slave_id) do
    ip = Keyword.fetch!(opts, :ip)
    port = Keyword.get(opts, :port, 502)
    timeout = Keyword.get(opts, :timeout, 5000)

    case Modbux.Tcp.Client.start_link(ip: ip, tcp_port: port, timeout: timeout, active: false) do
      {:ok, client_pid} ->
        case Modbux.Tcp.Client.connect(client_pid) do
          :ok ->
            {:ok, %{transport: :tcp, client: client_pid, slave_id: slave_id}}

          {:error, reason} ->
            {:stop, {:connect_failed, reason}}
        end

      {:error, reason} ->
        {:stop, reason}
    end
  end

  defp init_rtu(opts, slave_id) do
    tty = Keyword.fetch!(opts, :tty)
    timeout = Keyword.get(opts, :timeout, 3000)

    uart_opts = [
      speed: 9600,
      data_bits: 8,
      stop_bits: 1,
      parity: :none,
      rx_framing_timeout: 500
    ]

    case Modbux.Rtu.Master.start_link(
           tty: tty,
           timeout: timeout,
           uart_opts: uart_opts,
           active: false
         ) do
      {:ok, master_pid} ->
        {:ok, %{transport: :rtu, client: master_pid, slave_id: slave_id}}

      {:error, reason} ->
        {:stop, reason}
    end
  end

  @impl true
  def handle_call({:read, address, count}, _from, state) do
    result = do_read(state, address, count)
    {:reply, result, state}
  end

  def handle_call({:write, address, values}, _from, state) do
    result = do_write(state, address, values)
    {:reply, result, state}
  end

  # Lambda uses FC 0x03 for reads and FC 0x10 for writes.
  # Modbux maps:
  #   {:rhr, slave, addr, count} -> FC 0x03 (read holding registers)
  #   {:phr, slave, addr, values} -> FC 0x06 (single) or FC 0x10 (multiple)

  defp do_read(%{transport: :tcp, client: pid, slave_id: sid}, address, count) do
    # TCP client uses request/confirmation pattern
    :ok = Modbux.Tcp.Client.request(pid, {:rhr, sid, address, count})
    Modbux.Tcp.Client.confirmation(pid)
  end

  defp do_read(%{transport: :rtu, client: pid, slave_id: sid}, address, count) do
    Modbux.Rtu.Master.request(pid, {:rhr, sid, address, count})
  end

  defp do_write(%{transport: :tcp, client: pid, slave_id: sid}, address, values) do
    :ok = Modbux.Tcp.Client.request(pid, {:phr, sid, address, values})
    case Modbux.Tcp.Client.confirmation(pid) do
      :ok -> :ok
      {:ok, _} -> :ok
      error -> error
    end
  end

  defp do_write(%{transport: :rtu, client: pid, slave_id: sid}, address, values) do
    Modbux.Rtu.Master.request(pid, {:phr, sid, address, values})
  end
end
