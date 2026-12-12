// mutex contention: k goroutines each add one to a shared counter n times, every addition under
// the counter's mutex.
package main

import (
	"fmt"
	"os"
	"strconv"
	"sync"
)

func main() {
	k, _ := strconv.Atoi(os.Args[1])
	n, _ := strconv.Atoi(os.Args[2])
	var mu sync.Mutex
	var counter int64
	var wg sync.WaitGroup
	for range k {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for range n {
				mu.Lock()
				counter++
				mu.Unlock()
			}
		}()
	}
	wg.Wait()
	fmt.Println(counter)
}
