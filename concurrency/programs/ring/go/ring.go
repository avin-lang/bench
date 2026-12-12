// ring: n goroutines in a ring, each joined to the next by an unbuffered channel, pass a token
// that counts down from hops. The goroutine that receives it at zero reports its place.
package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	n, _ := strconv.Atoi(os.Args[1])
	hops, _ := strconv.Atoi(os.Args[2])
	links := make([]chan int, n)
	for k := range links {
		links[k] = make(chan int)
	}
	done := make(chan int, 1)
	for k := range n {
		inbox, next := links[k], links[(k+1)%n]
		go func() {
			for {
				token := <-inbox
				if token == 0 {
					done <- k
					return
				}
				next <- token - 1
			}
		}()
	}
	links[0] <- hops
	fmt.Println(<-done)
}
