= Introduction

== Background

Rebalancing a bicycle network involves choosing truck routes and deciding how many bicycles to load or unload at each stop @raviv2013. We fix the route between two stations to isolate the loading decision.

== Problem statement

A dispatcher must load a truck before the first riders arrive. Sending too few bicycles to station A leaves a queue there. Sending too many simply moves the queue to station B. How many bicycles should the dispatcher move when the split of demand is uncertain?

== Approach

Following the robust optimization framework @bertsimas2011, we specify a range of possible demands. We evaluate a decision by the number of riders it can serve even under the least favorable split. This criterion requires no probabilities for individual demand scenarios.
