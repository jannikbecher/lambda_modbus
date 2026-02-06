defmodule LambdaModbus.MixProject do
  use Mix.Project

  def project do
    [
      app: :lambda_modbus,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: "Lambda Wärmepumpen (Heat Pump) Modbus TCP & RTU protocol implementation"
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:modbux, "~> 0.3.14"},
      {:ex_doc, "~> 0.31", only: :dev, runtime: false}
    ]
  end
end
