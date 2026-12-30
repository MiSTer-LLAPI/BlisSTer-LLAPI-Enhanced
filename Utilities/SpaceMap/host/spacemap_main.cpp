// SPDX-License-Identifier: GPL-3.0-or-later
// Main_MiSTer adapter: SPI is used only from the main poll thread.
#include "spacemap_main.h"
#include "spacemap_session.h"
#include "user_io.h"
#include "spi.h"
#include <chrono>
#include <future>
#include <memory>
#include <vector>
void spacemap_live_poll(bool active){
 static std::shared_ptr<spacemap::Session> session;
 static std::future<std::vector<uint8_t>> job;
 static bool was_active=false,discard=false;
 if(active!=was_active){was_active=active;if(!active){discard=true;session.reset();}}
 if(job.valid()){
  if(job.wait_for(std::chrono::milliseconds(0))!=std::future_status::ready)return;
  try{
   auto report=job.get();
   if(active&&!discard&&report.size()==2887){
    user_io_set_index(1);
    user_io_file_info("SPM");
    user_io_set_download(1);
    user_io_file_tx_data(report.data(),report.size());
    user_io_set_download(0);
   }
  }catch(...){/* FPGA request expires and can be retried; no SPI on failure. */}
  discard=false;
 }
 if(!active)return;
 if(!session)session=std::make_shared<spacemap::Session>("/media/fat");
 uint16_t req=spi_uio_cmd(UIO_CHK_UPLOAD);
 if((req&255)!=1)return;
 uint8_t cmd=req>>8;
 if(!((cmd>=0x80&&cmd<=0x84)||(cmd>=0x90&&cmd<=0x95)))return;
 auto copy=session;
 try{job=std::async(std::launch::async,[copy,cmd]{return copy->request(cmd);});}catch(...){}
}
