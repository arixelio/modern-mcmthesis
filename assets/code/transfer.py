def served(x):
    return min(6 + x, 9) + min(6 - x, 3)


for x in range(5):
    print(x, served(x))
