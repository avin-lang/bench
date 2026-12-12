// fan-out/fan-in: a producer sends jobs numbers into a channel, workers goroutines each take
// numbers from it, do a little arithmetic on each and send the result on, and a collector sums
// the results.
package main

import (
	"fmt"
	"os"
	"strconv"
	"sync"
)

// About a microsecond of arithmetic: a thousand steps of a 64-bit linear congruential generator.
func work(seed int) int64 {
	x := int64(seed)
	for range 1000 {
		x = x*6364136223846793005 + 1442695040888963407
	}
	return x & 65535
}

func main() {
	jobs, _ := strconv.Atoi(os.Args[1])
	workers, _ := strconv.Atoi(os.Args[2])
	tasks := make(chan int, 1024)
	results := make(chan int64, 1024)
	go func() {
		for j := range jobs {
			tasks <- j
		}
		close(tasks)
	}()
	var crew sync.WaitGroup
	for range workers {
		crew.Add(1)
		go func() {
			defer crew.Done()
			for j := range tasks {
				results <- work(j)
			}
		}()
	}
	go func() {
		crew.Wait()
		close(results)
	}()
	sum := make(chan int64)
	go func() {
		var s int64
		for r := range results {
			s += r
		}
		sum <- s
	}()
	fmt.Println(<-sum)
}
