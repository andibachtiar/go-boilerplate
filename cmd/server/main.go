package main

import (
	"context"
	"log"

	"github.com/github.com/andibachtiar/go-boilerplate/internal/config"
	"github.com/github.com/andibachtiar/go-boilerplate/internal/server/http"
	"golang.org/x/sync/errgroup"
)

func main() {
	cfg := config.Load()

	g, ctx := errgroup.WithContext(context.Background())

	g.Go(func() error {
		return http.Run(ctx, cfg.HTTPAddr)
	})
	// g.Go(func() error {
	// 	return grpc.Run(ctx, cfg.HTTPAddr)
	// })
	// g.Go(func() error {
	// 	return ws.Run(ctx, cfg.HTTPAddr)
	// })

	if err := g.Wait(); err != nil {
		log.Fatal(err)
	}
}
