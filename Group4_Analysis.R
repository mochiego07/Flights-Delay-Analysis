# Group 4 | January 2024 | AA (American Airlines) vs DL (Delta Air Lines)
# Outcome: arrival at least 15 minutes late (ArrDel15 = 1).
# Exclude cancelled/diverted flights and invalid outcomes or airline codes.
# Main contrast: AA minus DL; practical threshold = 0.02.
# Secondary contrasts retained only as exploratory reproducibility outputs.
# Select and load the CSV once
flights <- read.csv(file.choose(), check.names = FALSE)
set.seed(2024)
keep <- c("FlightDate", "Marketing_Airline_Network", "Origin", "Dest", "Flight_Number_Marketing_Airline", "CRSDepTime", "ArrDel15", "Cancelled", "Diverted", "ArrDelayMinutes")
d <- flights[, keep]
stopifnot(nrow(d)==582425, all(substr(d$FlightDate,1,7)=='2024-01'))
print(colSums(is.na(d))); print(table(d$Cancelled,d$Diverted)); print(sum(duplicated(d[,keep[1:6]])))
c <- subset(d,Cancelled==0 & Diverted==0 & ArrDel15 %in% 0:1 & !is.na(Marketing_Airline_Network) & Marketing_Airline_Network!='')
stopifnot(nrow(c)==558715,sum(c$ArrDel15)==134575,all(c$ArrDel15==(c$ArrDelayMinutes>=15)))
c$period <- ifelse(c$FlightDate >= '2024-01-08' & c$FlightDate <= '2024-01-21','Middle','Rest')
print(table(c$Marketing_Airline_Network,c$ArrDel15)); print(sum(c$ArrDelayMinutes>360))
dir.create('results',showWarnings=FALSE)
posterior_rows <- list(); difference_rows <- list()
compare <- function(field,groups,a,b){
 draws <- list(); for(g in groups){ y <- c$ArrDel15[c[[field]]==g]; A <- a+sum(y); B <- b+length(y)-sum(y); print(c(group=g,n=length(y),late=sum(y),mean=A/(A+B),qbeta(c(.025,.975),A,B))); posterior_rows[[length(posterior_rows)+1]] <<- data.frame(field=field,group=g,a=a,b=b,n=length(y),late=sum(y),mean=A/(A+B),lower=qbeta(.025,A,B),upper=qbeta(.975,A,B)); draws[[g]] <- rbeta(300000,A,B) }
 delta <- draws[[1]]-draws[[2]]; print(c(mean=mean(delta),quantile(delta,c(.025,.975)),prob_positive=mean(delta>0),prob_gt_2pp=mean(delta>.02))); difference_rows[[length(difference_rows)+1]] <<- data.frame(field=field,first=groups[1],second=groups[2],a=a,b=b,mean=mean(delta),lower=unname(quantile(delta,.025)),upper=unname(quantile(delta,.975)),prob_positive=mean(delta>0),prob_gt_2pp=mean(delta>.02)); draws
}
for(a in c(1,20)){ b <- if(a==1) 1 else 80; cat('Prior',a,b,'\n'); z <- compare('Marketing_Airline_Network',c('AA','DL'),a,b); if(a==1) main <- z; compare('Origin',c('ORD','ATL'),a,b); compare('period',c('Middle','Rest'),a,b) }
write.csv(do.call(rbind,posterior_rows),'results/posteriors.csv',row.names=FALSE)
write.csv(do.call(rbind,difference_rows),'results/differences.csv',row.names=FALSE)
write.csv(as.data.frame.matrix(table(c$Marketing_Airline_Network,c$ArrDel15)),'results/airline_counts.csv')
write.csv(data.frame(raw=nrow(d),cancelled=sum(d$Cancelled==1),diverted=sum(d$Diverted==1),eligible=nrow(c),late=sum(c$ArrDel15)),'results/cleaning.csv',row.names=FALSE)
png('results/rates.png',1400,700,res=140); par(cex=1.15); barplot(100*tapply(c$ArrDel15,c$Marketing_Airline_Network,mean),ylab='Late arrivals (%)'); dev.off()
png('results/posterior.png',1400,700,res=140); par(cex=1.15); plot(density(100*main$AA),xlim=c(19,29),main='Posterior densities',xlab='Delay probability (%)'); lines(density(100*main$DL),col=4); legend('top',c('AA','DL'),col=c(1,4),lty=1); dev.off()
q <- subset(c,Marketing_Airline_Network %in% c('AA','DL')); rates <- tapply(q$ArrDel15,list(q$FlightDate,q$Marketing_Airline_Network),mean)
png('results/daily.png',1400,700,res=140); par(cex=1.15); matplot(1:31,100*rates,type='l',lty=1,xlab='January day',ylab='Late arrivals (%)'); legend('topright',colnames(rates),col=1:2,lty=1); dev.off()
png('results/ppc.png',1600,750,res=140); par(mfrow=c(1,2),cex=1.1); ppc_rows <- list(); for(g in c('AA','DL')){ s <- subset(q,Marketing_Airline_Network==g); n <- as.numeric(table(s$FlightDate)); y <- as.numeric(tapply(s$ArrDel15,s$FlightDate,sum)); theta <- main[[g]][1:4000]; rep <- sapply(n,function(k) rbinom(4000,k,theta)/k); lo <- apply(rep,2,quantile,.025); hi <- apply(rep,2,quantile,.975); plot(1:31,100*y/n,type='l',ylim=c(0,65),main=g,xlab='January day',ylab='Late arrivals (%)'); polygon(c(1:31,31:1),100*c(lo,rev(hi)),col=adjustcolor('skyblue',.5),border=NA); lines(1:31,100*y/n); ppc_rows[[g]] <- data.frame(airline=g,day=1:31,n=n,late=y,lower=lo,upper=hi,outside=y/n<lo | y/n>hi); print(c(airline=g,outside=sum(y/n<lo | y/n>hi))) }; dev.off()
print(sessionInfo())

write.csv(do.call(rbind,ppc_rows),'results/predictive_daily.csv',row.names=FALSE)
write.csv(rates,'results/daily_rates.csv')
png('results/difference.png',1400,700,res=140)
par(cex=1.15)
plot(density(100*(main$AA-main$DL)),xlim=c(0,8),main='Posterior difference: AA minus DL',xlab='Difference (percentage points)',lwd=2,col='#173B63')
abline(v=c(0,2),col=c('grey40','firebrick'),lty=2,lwd=2)
legend('topleft',c('Zero difference','Practical threshold (2 pp)'),col=c('grey40','firebrick'),lty=2,bty='n')
dev.off()
writeLines(capture.output(sessionInfo()),'results/session_info.txt')
