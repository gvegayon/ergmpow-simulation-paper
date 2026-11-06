library(devtools)
install_github("https://github.com/gvegayon/ergmpow")

library(ergmpow)
###conditions to vary
  #sizes: c(15,30,50,100,500)
  #mean degree: 3:12

sizes<-c(15,30,50,100,500)
m_degree<-3:12

for(entry in 1:length(sizes)){
  for(k in 1:length(m_degree)){

  for(i in 1:100){
    
    n_size<-sizes[entry]
    deg<-m_degree[k]
    
      net_desc <- pow_net_prior(size ~n_size, 
                              mean_degree ~ deg,
                              node('gender') ~ bernoulli(p = 0.5))
      
      req <- pow_calc(net_desc ~ 0.5 * nodematch('gender') + 
                        0.2 * gwesp(.3,fixed=T) +
                        .2*gwdsp(.2,fixed=T),
                    pow = c(.95), n_setups = 10)
    
      curve<-pow_curve(attr(req, "information"), n = 1:40)
  
      
      req$i<-i
      req$size<-sizes[entry]
      req$m_deg<-m_degree[k]
      
      curve$i<-i
      curve$size<-sizes[entry]
      curve$m_deg<-m_degree[k]
      
      if(i == 1){
        main_out<-req
        curve_out<-curve
      }else{
        main_out<-rbind.data.frame(main_out,
                                   req)
        
        curve_out<-rbind.data.frame(curve_out,
                                curve)
      }
      
      file_name<-paste("simulation",i,"mean deg",
                       m_degree[k],"net size",sizes[entry])
      
   #   save(main_out,curve,i,n_size,deg,
    #       file=file_name)
      print(paste(file_name," done."))
   }
    
  }  

}


