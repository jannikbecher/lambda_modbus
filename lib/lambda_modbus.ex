defmodule LambdaModbus do
  @moduledoc """
  Lambda Wärmepumpen (Heat Pump) Modbus TCP & RTU protocol implementation.

  Implements the Lambda Modbus communication protocol (dated 13.02.2025)
  for reading operational data and controlling Lambda heat pump systems
  via Modbus TCP/IP or RS485 RTU using the `modbux` library.

  ## Supported Modules

  | Module          | Index | Max Instances | Description |
  |----------------|-------|---------------|-------------|
  | General        | 0     | Fixed (2)     | Ambient temp (sub 0), E-Manager (sub 1) |
  | Heat Pump      | 1     | 3             | Compressor unit data, requests |
  | Boiler (DHW)   | 2     | 5             | Domestic hot water storage |
  | Buffer         | 3     | 5             | Buffer storage |
  | Solar          | 4     | 2             | Solar thermal collector |
  | Heating Circuit| 5     | 12            | Floor/radiator heating circuits |

  ## Register Addressing

  Lambda uses a 4-digit structured address: `XYZZ`

  - `X` = Index (module type, 0-5)
  - `Y` = Subindex (module instance, 0-9)
  - `ZZ` = Number (data point, 00-99)

  Example: Heat Pump 2, flow temperature = `1104`

  ## Communication

  - Function codes: 0x03 (read) and 0x10 (write) only
  - TCP: Port 502, Unit ID 1, keep connection alive (do NOT reconnect per request)
  - RTU: 9600 baud, 8N1, 120Ω termination required
  - Communication timeout: 1 minute
  - Writable data points 00-49: must refresh within 5 minutes
  - Writable data points 50+: stored permanently

  ## Quick Start (TCP)

      {:ok, conn} = LambdaModbus.Connection.start_link(
        transport: :tcp,
        ip: {192, 168, 0, 47},
        port: 502
      )

      {:ok, temp} = LambdaModbus.Connection.read_hp_flow_temp(conn)
      {:ok, cop} = LambdaModbus.Connection.read_hp_cop(conn)
      {:ok, snapshot} = LambdaModbus.Connection.read_hp_snapshot(conn)

  ## Quick Start (RTU)

      {:ok, conn} = LambdaModbus.Connection.start_link(
        transport: :rtu,
        tty: "/dev/ttyUSB0",
        slave_id: 1
      )

      {:ok, state} = LambdaModbus.Connection.read_hp_operating_state(conn)

  ## Architecture

  - `LambdaModbus.Connection` - GenServer for TCP/RTU, high-level read/write API
  - `LambdaModbus.Address` - Register address builder (Index/Subindex/Number)
  - `LambdaModbus.Registers.*` - Register definitions per module type
  - `LambdaModbus.DataTypes` - INT16/UINT16/INT32 encoding/decoding, temperature scaling
  - `LambdaModbus.Status` - State/mode/error code decoding for all modules
  """
end
