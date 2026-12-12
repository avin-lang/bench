// ping-pong: two goroutines hand a number back and forth over two unbuffered channels, rounds
// times each way, so every hand-over is a switch and a wake.
package main

import (
	"fmt"
	"os"
	"strconv"
	"sync"
)

func main() {
	rounds, _ := strconv.Atoi(os.Args[1])
	ping := make(chan int)
	pong := make(chan int)
	var total int64
	var wg sync.WaitGroup
	wg.Add(2)
	go func() {
		defer wg.Done()
		for i := range rounds {
			ping <- i
			total += int64(<-pong)
		}
	}()
	go func() {
		defer wg.Done()
		for range rounds {
			pong <- (<-ping) + 1
		}
	}()
	wg.Wait()
	fmt.Println(total)
}
