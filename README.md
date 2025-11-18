# Install Manager 18.04

install-manager is a tool that helps you easily install libraries and tools required for operation.

## Add submodule

~~~
$ git submodule init
$ git submodule update
~~~

## Check cuda & nvcc

~~~
# How to check cuda
$ nvidia-smi

# How to check nvcc
$ nvcc --version

# add environment variable
$ vi ~/.bashrc
$ export PATH=/usr/local/cuda-11.4/bin${PATH:+:${PATH}}
$ export LD_LIBRARY_PATH=:/usr/local/cuda-11.4/lib64${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}
$ source ~/.bashrc
~~~

## Run

~~~
$ chmod +x install_manager.sh # require root permission
$ ./install_manager.sh [option]
~~~

## Options

 -h | --help   :  help screen

 -q | --quick  :  automatic installation with default settings
 - (Required options: id, password, cudnn, tensorrt)

 --gpu         :  enable installing gpu libraries
 
 --jetson      :  enable installing jetson libraries
 
 --cuda        :  cuda run file path
 
 --cudnn       :  cudnn tar.gz path
 
 --tensorrt    :  tensorrt tar.gz path
 
 --id          :  bitbucket id
 
 --password    :  bitbucket password
 
 --apt-reset   :  apt configure reset
