package config

type Config struct {
	HTTPAddr string
}

func Load() *Config {
	cfg := &Config{
		HTTPAddr: "127.0.0.1:8000",
	}
	return cfg
}
