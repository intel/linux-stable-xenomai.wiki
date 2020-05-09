# 目录
* [1 概述](#1-概述)
* [2 环境配置](#2-环境配置)
* [3 源代码下载](#3-源代码下载)
* [4 软件包构建](#4-软件包构建)
* [5 新内核安装](#5-新内核安装)
* [6 测试工具安装](#6-测试工具安装)
* [7 BIOS 调整](#7-BIOS-调整)
* [8 测试例运行](#8-测试例运行)
* [9 Further Read](#9-further-read)
* [10 Support](#10-support)

***

## 1. 概述
本文档讲述了如何基于Ubuntu搭建一个xenomai测试环境。\
Xenomai 3.x official document for install and setup is here: [Setting_Up](https://gitlab.denx.de/Xenomai/xenomai/-/wikis/Setting_Up) \
This wiki page is a simplified guide focus on x86_64 uefi hardware.

## 2. 环境配置
安装 Ubuntu Desktop 18.04
  [https://ubuntu.com/tutorials/tutorial-install-ubuntu-desktop](https://ubuntu.com/tutorials/tutorial-install-ubuntu-desktop)

[optional]Proxy setting for apt install (on Ubuntu 18.04) if your network is under proxy: \
make sure current shell have valid environment variables for proxy by: 
```
$env | grep -i proxy
>http_proxy=http://xxx.abc.com:8080/
>https_proxy=http://xxx.abc.com:8080/
```
write these environment variables to /etc/environment: \
```
$sudo su
#printf "\n\nhttp_proxy=${http_proxy}\nhttps_proxy=${https_proxy}\n\n" >> /etc/environment
```

安装相关工具集合，主要包括源代码下载工具，编译所必须的工具和库。
  ```
  sudo apt update
  sudo apt install vim ssh
  sudo apt install -y git build-essential libssl-dev libelf-dev iasl python nasm openssl gcc-multilib bison flex 
  ```

## 3. 源代码下载
从如下的github仓库获取完整的xenomai源代码。
  [https://github.com/intel/linux-stable-xenomai](https://github.com/intel/linux-stable-xenomai)
  
  ```
  mkdir workspace && cd workspace
  git clone https://github.com/intel/linux-stable-xenomai
  cd linux-stable-xenomai
  git checkout F/4.19.59/base/ipipe/xenomai_3.1
  ```

## 4. 软件包构建
新建一个'out'子目录，用于保存编译过程文件，然后开始版本编译。

  ```
  mkdir ../out
  cp arch/x86/configs/xenomai_test_defconfig ../out/.config
  make O=../out oldconfig
  make bindeb-pkg O=../out KDEB_PKGVERSION=3.1 -j$(nproc --all)
  ```
如果编译成功，将在'../'目录下生成如下deb软件包。

![build](https://raw.githubusercontent.com/wiki/intel/linux-stable-xenomai/images/build.jpg)

## 5. 新内核安装
在目标板上安装新生成的内核软件包。

  ```
  sudo dpkg -i linux-image-4.19.59-xenomai+_3.1_amd64.deb
  sudo dpkg -i linux-headers-4.19.59-xenomai+_3.1_amd64.deb
  sudo dpkg -i linux-libc-dev_3.1_amd64.deb
  ```
更新'/etc/default/grub' 文件内的GRUB_CMDLINE_LINUX值为"[value of kernel-cmdline](tools/kernel-cmdline.txt)"，运行grub配置更新，使新GRUB_CMDLINE_LINUX生效。  
在本例中，cpu1将被配置为隔离态，保留给后续的时延测试程序专用。'isolcpus=1' 被添加到了GRUB_CMDLINE_LINUX里。相应的在后续"run_latency.sh"的脚本内，'taskset'命令指定了时延测试程序运行于cpu1.

  ```
  sudo nano /etc/default/grub
  sudo update-grub
  ```
![build](https://raw.githubusercontent.com/wiki/intel/linux-stable-xenomai/images/cmdline.jpg)

启动时选择正确的内核版本。


  ```
  reboot
  ```
![build](https://raw.githubusercontent.com/wiki/intel/linux-stable-xenomai/images/reboot.jpg)

## 6. 测试工具安装
从xenomai.org下载'xenomai-3.1.tar.bz2'软件压缩包，完成配置、编译及程序安装过程。时延测试程序'latency'将被安装在'/opt/xenomai-3.1/bin'子目录中。

  ```
  wget https://xenomai.org/downloads/xenomai/stable/xenomai-3.1.tar.bz2
  tar xvf xenomai-3.1.tar.bz2 
  cd xenomai-3.1
  ./configure --prefix=/opt/xenomai-3.1 --with-core=cobalt  --enable-smp  --enable-pshared 
  sudo make install
  sudo /opt/xenomai-3.1/bin/latency   ### successfully run means installation good!
  ```
Note: if "latency" program failed to run under root, please close group rt schedule policy use:

  `sudo sysctl -w kernel.sched_rt_runtime_us=-1`

'glmark2' 被用于xenomai时延测试时的背景程序, 如果测试板可以联网，可直接使用'apt-get'完成安装。

  ```
  sudo apt-get install glmark2
  ```
如果测试板无法联网，从以下链接可获取相应的deb软件包，完成手动安装。

[libpng12-0_1.2.54-1ubuntu1_amd64.deb](http://archive.ubuntu.com/ubuntu/pool/main/libp/libpng/libpng12-0_1.2.54-1ubuntu1_amd64.deb)  
[glmark2-data_2014.03+git20150611.fa71af2d-0ubuntu2_all.deb](http://archive.ubuntu.com/ubuntu/pool/universe/g/glmark2/glmark2-data_2014.03+git20150611.fa71af2d-0ubuntu2_all.deb)  
[glmark2_2014.03+git20150611.fa71af2d-0ubuntu2_amd64.deb](http://archive.ubuntu.com/ubuntu/pool/universe/g/glmark2/glmark2_2014.03+git20150611.fa71af2d-0ubuntu2_amd64.deb)  
[msr-tools_1.3-2build1_amd64.deb](http://archive.ubuntu.com/ubuntu/pool/main/m/msr-tools/msr-tools_1.3-2build1_amd64.deb)

  ```
  sudo dpkg -i libpng12-0_1.2.54-1ubuntu1_amd64.deb
  sudo dpkg -i glmark2-data_2014.03+git20150611.fa71af2d-0ubuntu2_all.deb
  sudo dpkg -i glmark2_2014.03+git20150611.fa71af2d-0ubuntu2_amd64.deb
  sudo dpkg -i msr-tools_1.3-2build1_amd64.deb
  ```

## 7. BIOS 调整
对于市场上大多数工控机而言，使用默认BIOS配置通常很难满足基本的实时性要求，一般需要在测试前修改与实时性相关的BIOS配置，以下是一些建议修改项：
* Disable any sleep & power saving;
* Disable Hyperthreading;
* Disable lower CPU power states (C states);
* Let memory & internal bus matrix running high, especial [SA GV];
* Reduce graphics frequency to minimum (100Hhz) if possible;

## 8. 测试例运行
下载以下运行脚本至目标板'/opt/'目录。

  [run_glmark2.sh](tools/run_glmark2.sh) \
  [run_latency.sh](tools/run_latency.sh) \
  [turnoff_rt-group-sched.sh](tools/turnoff_rt-group-sched.sh)

使用'chmod +x'命令为这些脚本文件添加可执行属性。在运行脚本前运行'uname -a'确认内核版本。

  ```
  chmod +x run_glmark2.sh run_latency.sh turnoff_rt-group-sched.sh
  uname -a
  ```

新打开一个terminal窗口, 执行 `./run_glmark2.sh`  
新打开一个terminal窗口, 执行 `sudo ./run_latency.sh`  
If meet error(operation not permitted), execute \
`sudo ./turnoff_rt-group-sched.sh`  then `sudo ./run_latency.sh`  

## 9. Further Read

[resource-director-technology](https://www.intel.cn/content/www/cn/zh/architecture-and-technology/resource-director-technology.html) \
[cache-allocation-technology (CAT)](https://www.intel.com/content/dam/www/public/us/en/documents/white-papers/cache-allocation-technology-white-paper.pdf) \
[intel-cmt-cat](https://github.com/intel/intel-cmt-cat) 

## 10. Support

Pls fill issue or send email to Xenomai maillist: xenomai@xenomai.org if any question rise, thanks.

***
