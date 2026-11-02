
# setwd("/home/lane/Dropbox/lane2026/ICProducaoIndustrial/")

d <- read.csv(
  "ipeadataPI.csv"
)

names(d)
y <- d[,2]
c <- c(d[,2])
c

ts.plot(ts(y,freq=12,start=2002), xlab="", type="l")

? stl
yts<- ts(y,freq=12,start=2002)
plot(stl(yts, "per"))
plot(stl(nottem, s.window = 7, t.window = 50, t.jump = 1))

trend <- seq(1,295)


