= Model formulation and solution <model>

== Shortage at each station

If $d > s$, station A turns away $d - s$ riders. If $d < s$, station B faces the same imbalance in the opposite direction. Adding the two nonnegative shortages gives

$ L(x,d) = max(d-s, 0) + max(s-d, 0) = abs(d-s). $ <loss>

== Optimal transfer

For any fixed stock, the largest distance in @loss occurs at an endpoint. The worst-case loss is therefore

$ W(x) = max(s-14, 26-s) = 6 + abs(x-8). $ <worst>

The absolute value in @worst vanishes only at $x = 8$. This transfer is feasible and leaves six missed pickups in either extreme scenario. No allocation can improve on six because the endpoints are twelve requests apart.
