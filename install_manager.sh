#!/bin/bash

# checking root permission
if [ "$EUID" -ne 0 ]; then
   echo "Please run as root"
   exit
fi

# 0. Parameter :
CUDA_FILE=""
CUDNN_FILE=""
TENSORRT_FILE=""

ENABLE_GPU=false
ENABLE_JETSON=false
ENABLE_APT_RESET=false
GIT_ID=""
GIT_PASSSWORD=""

INSTALL_PREFIX=/opt/laonpeople/3rdparty
INSTALL_PREFIX_PARENT="$(dirname "$INSTALL_PREFIX")"
UBUNTU_VERSION=$(lsb_release -cs)

# get options:
while (( "$#" )); do
    case "$1" in
        -h|--help)
            echo "Usage:"
            echo " $0 [options]"
            echo ""
            echo "Allowed options:"
            echo "  -h | --help   :  help screen"
            echo "  --gpu         :  enable installing gpu libraries"
            echo "  --jetson      :  enable installing jetson libraries"
            echo "  --cuda        :  cuda run file path"
            echo "  --cudnn       :  cudnn tar.gz path"
            echo "  --tensorrt    :  tensorrt tar.gz path"
            echo "  --id          :  bitbucket id"
            echo "  --password    :  bitbucket password"
            echo "  --apt-reset   :  apt configure reset"
            exit 0
            ;;
        --gpu)
            ENABLE_GPU=true
            shift
            ;;
        --jetson)
            ENABLE_JETSON=true
            shift
            ;;
        --cuda)    # CUDA
            if [ -n "$2" ] && [ ${2:0:1} != "-" ]; then
                CUDA_FILE=$2
                if ! [ -f "${CUDA_FILE}" ]; then
                    echo "not found cuda file : ${CUDA_FILE}"
                    exit 1
                fi
                shift 2
            else
                echo "Error: Argument for $1 is missing" >&2
                exit 1
            fi
            ;;
        --cudnn)   # CUDNN
            if [ -n "$2" ] && [ ${2:0:1} != "-" ]; then
                CUDNN_FILE=$2
                if ! [ -f "${CUDNN_FILE}" ]; then
                    echo "not found cudnn file : ${CUDNN_FILE}"
                    exit 1
                fi
                shift 2
            else
                echo "Error: Argument for $1 is missing" >&2
                exit 1
            fi
            ;;
       --tensorrt) # TENSORRT
            if [ -n "$2" ] && [ ${2:0:1} != "-" ]; then
                TENSORRT_FILE=$2
                if ! [ -f "${TENSORRT_FILE}" ]; then
                    echo "not found tensorrt file : ${TENSORRT_FILE}"
                    exit 1
                fi
                shift 2
            else
                echo "Error: Argument for $1 is missing" >&2
                exit 1
            fi
            ;;
       --id)       # bitbucket id
            if [ -n "$2" ] && [ ${2:0:1} != "-" ]; then
                GIT_ID=$2
                shift 2
            else
                echo "Error: Argument for $1 is missing" >&2
                exit 1
            fi
            ;;
       --password) # bitbucket password
            if [ -n "$2" ] && [ ${2:0:1} != "-" ]; then
                GIT_PASSWORD=$2
                shift 2
            else
                echo "Error: Argument for $1 is missing" >&2
                exit 1
            fi
            ;;
        --apt-reset) # apt reset
            ENABLE_APT_RESET=true
            shift
            ;;
        -*|--*)    # unsupported flags
            echo "Error: Unsupported flag: $1" >&2
            echo "$0 -h for help message" >&2
            exit 1
            ;;
    esac
done

## Find Libraries

# Find Cmake
if [ -f /usr/bin/cmake ] || [ -f /usr/local/bin/cmake ]; then
    EXIST_CMAKE=true
else
    EXIST_CMAKE=false
fi

# Find Boost
if [ -f ${INSTALL_PREFIX}/lib/libboost_filesystem.a ] \
    && [ -f ${INSTALL_PREFIX}/lib/libboost_program_options.a ] \
    && [ -f ${INSTALL_PREFIX}/lib/libboost_timer.a ] \
    && [ -f ${INSTALL_PREFIX}/lib/libboost_log.a ] \
    && [ -f ${INSTALL_PREFIX}/lib/libboost_system.a ] \
    && [ -f ${INSTALL_PREFIX}/lib/libboost_log_setup.a ] \
    && [ -f ${INSTALL_PREFIX}/lib/libboost_prg_exec_monitor.a ] \
    && [ -f ${INSTALL_PREFIX}/lib/libboost_thread.a ]; then
    EXIST_BOOST=true
else
    EXIST_BOOST=false
fi

# Find jsoncpp
if [ -f ${INSTALL_PREFIX}/lib/libjsoncpp.a ]; then
    EXIST_JSONCPP=true
else
    EXIST_JSONCPP=false
fi

# Find yarn
if [ -f /usr/bin/yarn ] || [ -f /usr/local/bin/yarn ] ; then
    EXIST_YARN=true
else
    EXIST_YARN=false
fi

# Find unixODBC
if [ -f /usr/local/bin/odbcinst ] || [ -f /usr/bin/odbcinst ]; then
    EXIST_ODBC=true
else
    EXIST_ODBC=false
fi

# Find odbccpp
if [ -f ${INSTALL_PREFIX}/lib/libodbccpp.so ]; then
    EXIST_ODBCCPP=true
else
    EXIST_ODBCCPP=false
fi

# Find odbc-mariadb driver
if [ -f /usr/lib/libmaodbc.so ] || [ -f /usr/local/lib/libmaodbc.so ]; then
    EXIST_ODBC_MARIA=true
else
    EXIST_ODBC_MARIA=false
fi

# Find mariadb
if [ -f /usr/bin/mariadb ] || [ -f /usr/local/bin/mariadb ]; then
    EXIST_MARIA=true
else
    EXIST_MARIA=false
fi

# Find Redis Plus Plus
if [ -f ${INSTALL_PREFIX}/lib/libredis++.so ]; then
    EXIST_REDIS_PLUS_PLUS=true
else
    EXIST_REDIS_PLUS_PLUS=false
fi

# Find libarchive
if [ -f /usr/local/lib/libarchive.so ] || [ -f /usr/lib/libarchive.so ]; then
    EXIST_LIBARCHIVE=true
else
    EXIST_LIBARCHIVE=false
fi

# Find websocketpp
if [ -d ${INSTALL_PREFIX}/include/websocketpp ]; then
    EXIST_WEBSOCKETPP=true
else
    EXIST_WEBSOCKETPP=false
fi

# Find mqtt
if [ -f ${INSTALL_PREFIX}/lib/libpaho-mqtt3a.a ] \
    && [ -f ${INSTALL_PREFIX}/lib/libpaho-mqttpp3.a ]; then
    EXIST_MQTT=true
else
    EXIST_MQTT=false
fi

# Find zipper
if [ -f ${INSTALL_PREFIX}/lib/libzipper.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libzipper.so ]; then
    EXIST_ZIPPER=true
else
    EXIST_ZIPPER=false
fi

# Find CUDA
if [ -d /usr/local/cuda ]; then
    EXIST_CUDA=true
else
    EXIST_CUDA=false
fi

# Find CUDNN
if [ -f /usr/local/cuda/lib64/libcudnn.so ] || [ -f /usr/lib/aarch64-linux-gnu/libcudnn.so ]; then
    EXIST_CUDNN=true
else
    EXIST_CUDNN=false
fi

# Find TENSORRT
if [ -f ${INSTALL_PREFIX}/lib/libnvinfer.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libnvinfer_plugin.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libnvparsers.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libnvonnxparser.so ]; then
    EXIST_TENSORRT=true
elif [ -f /usr/lib/aarch64-linux-gnu/libnvinfer.so ] \
    && [ -f /usr/lib/aarch64-linux-gnu/libnvinfer_plugin.so ] \
    && [ -f /usr/lib/aarch64-linux-gnu/libnvparsers.so ] \
    && [ -f /usr/lib/aarch64-linux-gnu/libnvonnxparser.so ]; then
    EXIST_TENSORRT=true
else
    EXIST_TENSORRT=false
fi

# Find TENSORRT_VERSION
if [ -f ${INSTALL_PREFIX}/share/tensorrt_info.txt ]; then
    EXIST_TENSORRT_VERSION=true
else
    EXIST_TENSORRT_VERSION=false
fi

# Find OPENCV
if [ -f ${INSTALL_PREFIX}/lib/libopencv_world.so ]; then
    EXIST_OPENCV=true
else
    EXIST_OPENCV=false
fi

# Find FFMPEG
if [ -f ${INSTALL_PREFIX}/lib/libavcodec.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libavdevice.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libavfilter.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libavformat.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libavutil.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libswscale.so ] \
    && [ -f ${INSTALL_PREFIX}/lib/libswresample.so ]; then
    EXIST_FFMPEG=true
else
    EXIST_FFMPEG=false
fi

# Find Darknet
if [ -f ${INSTALL_PREFIX}/lib/libdarknet.so ]; then
    EXIST_DARKNET=true
else
    EXIST_DARKNET=false
fi

# Find tasupdater2
if [ -f /opt/laonpeople/tasupdater2/bin/tasupdater2 ]; then
    EXIST_TASUPDATER2=true
else
    EXIST_TASUPDATER2=false
fi

# Find tasmanager
if [ -f /opt/laonpeople/tasmanager/bin/tasmanager ]; then
    EXIST_TASMANAGER=true
else
    EXIST_TASMANAGER=false
fi

## Set Default Value
if [ $EXIST_CMAKE == true ]; then
    INSTALL_CMAKE=OFF
else
    INSTALL_CMAKE=ON
fi

if [ $EXIST_BOOST == true ]; then
    INSTALL_BOOST=OFF
else
    INSTALL_BOOST=ON
fi

if [ $EXIST_JSONCPP == true ]; then
    INSTALL_JSONCPP=OFF
else
    INSTALL_JSONCPP=ON
fi

if [ $EXIST_YARN == true ]; then
    INSTALL_YARN=OFF
else
    INSTALL_YARN=ON
fi

if [ $EXIST_ODBC == true ]; then
    INSTALL_ODBC=OFF
else
    INSTALL_ODBC=ON
fi #EXIST_ODBCCPP


if [ $EXIST_ODBCCPP == true ]; then
    INSTALL_ODBCCPP=OFF
else
    INSTALL_ODBCCPP=ON
fi

if [ $EXIST_ODBC_MARIA == true ]; then
    INSTALL_ODBC_MARIA=OFF
else
    INSTALL_ODBC_MARIA=ON
fi

if [ $EXIST_MARIA == true ]; then
    INSTALL_MARIA=OFF
else
    INSTALL_MARIA=ON
fi

if [ $EXIST_REDIS_PLUS_PLUS == true ]; then
    INSTALL_REDIS_PLUS_PLUS=OFF
else
    INSTALL_REDIS_PLUS_PLUS=ON
fi

if [ $EXIST_LIBARCHIVE == true ]; then
    INSTALL_LIBARCHIVE=OFF
else
    INSTALL_LIBARCHIVE=ON
fi

if [ $EXIST_WEBSOCKETPP == true ]; then
    INSTALL_WEBSOCKETPP=OFF
else
    INSTALL_WEBSOCKETPP=ON
fi

if [ $EXIST_MQTT == true ]; then
    INSTALL_MQTT=OFF
else
    INSTALL_MQTT=ON
fi

if [ $EXIST_ZIPPER == true ]; then
    INSTALL_ZIPPER=OFF
else
    INSTALL_ZIPPER=ON
fi

if [ $EXIST_CUDA == true ]; then
    INSTALL_CUDA=OFF
elif [ $ENABLE_GPU == true ] && [ -f $CUDA_FILE ]; then
    INSTALL_CUDA=ON
else
    INSTALL_CUDA=OFF
fi

if [ $EXIST_CUDNN == true ]; then
    INSTALL_CUDNN=OFF
elif [ $ENABLE_GPU == true ] && [ -f $CUDNN_FILE ]; then
    INSTALL_CUDNN=ON
else
    INSTALL_CUDNN=OFF
fi

if [ $EXIST_TENSORRT == true ]; then
    INSTALL_TENSORRT=OFF
elif [ $ENABLE_GPU == true ] && [ -f $TENSORRT_FILE ]; then
    INSTALL_TENSORRT=ON
else
    INSTALL_TENSORRT=OFF
fi

if [ $ENABLE_GPU == false ] || [ $EXIST_TENSORRT_VERSION == true ]; then
    INSTALL_TENSORRT_VERSION=OFF
else
    INSTALL_TENSORRT_VERSION=ON
fi

if [ $ENABLE_GPU == false ] || [ $EXIST_OPENCV == true ]; then
    INSTALL_OPENCV=OFF
else
    INSTALL_OPENCV=ON
fi

if [ $ENABLE_JETSON == true ]; then
    INSTALL_FFMPEG=OFF
elif [ $ENABLE_GPU == false ] || [ $EXIST_FFMPEG == true ]; then
    INSTALL_FFMPEG=OFF
else
    INSTALL_FFMPEG=ON
fi

if [ $ENABLE_GPU == false ] || [ $EXIST_DARKNET == true ]; then
    INSTALL_DARKNET=OFF
else
    INSTALL_DARKNET=ON
fi

if [ $EXIST_TASUPDATER2 == true ]; then
    INSTALL_TASUPDATER2=OFF
else
    INSTALL_TASUPDATER2=ON
fi

if [ $EXIST_TASMANAGER == true ]; then
    INSTALL_TASMANAGER=OFF
else
    INSTALL_TASMANAGER=ON
fi

# SELECT MENU
SELECT_BOXS=$(whiptail \
  --title "Installing Libraries" \
  --separate-output \
  --ok-button "OK [enter]" \
  --cancel-button "Cancel [esc]" \
  --checklist "Choose options" 22 64 15 \
  "cmake"       "(system) required for cmake build  "      $INSTALL_CMAKE \
  "boost"       "c++ source libraries"                     $INSTALL_BOOST \
  "jsoncpp"     "jsoncpp format read/writer"               $INSTALL_JSONCPP \
  "yarn"        "(system) web package manager"             $INSTALL_YARN \
  "unixODBC"    "(system) database connector"              $INSTALL_ODBC \
  "maodbc"      "(system) odbc mariadb driver"             $INSTALL_ODBC_MARIA \
  "odbccpp"     "odbc cpp wrapper"                         $INSTALL_ODBCCPP \
  "mariaDB"     "(system) MariaDB server"                  $INSTALL_MARIA \
  "redis++"     "(system) Redis client c++ library"        $INSTALL_REDIS_PLUS_PLUS \
  "archive"     "(system) tar compression & decompression" $INSTALL_LIBARCHIVE \
  "websocketpp" "websocket communication"                  $INSTALL_WEBSOCKETPP \
  "mqtt"        "mqtt communication"                       $INSTALL_MQTT \
  "zipper"      "zip compressing and decompressing"        $INSTALL_ZIPPER \
  "cuda"        "(system) gpu driver and library"          $INSTALL_CUDA \
  "cudnn"       "(system) gpu library extension"           $INSTALL_CUDNN \
  "tensorrt"    "(system) acceleration GPU"                $INSTALL_TENSORRT \
  "trtversion"  "check tensorrt version"                   $INSTALL_TENSORRT_VERSION \
  "ffmpeg"      "image streaming"                          $INSTALL_FFMPEG \
  "opencv"      "image processing."                        $INSTALL_OPENCV \
  "darknet"     "yolo inference"                           $INSTALL_DARKNET \
  "tasupdater2"  "tas updater2 application"                $INSTALL_TASUPDATER2 \
  "tasmanager"  "tas manager application"                  $INSTALL_TASMANAGER 3>&1 1>&2 2>&3)

# SET ON/OFF -> true/false
INSTALL_CMAKE=false
INSTALL_BOOST=false
INSTALL_JSONCPP=false
INSTALL_YARN=false
INSTALL_ODBC=false
INSTALL_ODBCCPP=false
INSTALL_ODBC_MARIA=false
INSTALL_MARIA=false
INSTALL_REDIS_PLUS_PLUS=false
INSTALL_LIBARCHIVE=false
INSTALL_WEBSOCKETPP=false
INSTALL_MQTT=false
INSTALL_ZIPPER=false
INSTALL_CUDA=false
INSTALL_CUDNN=false
INSTALL_TENSORRT=false
INSTALL_TENSORRT_VERSION=false
INSTALL_OPENCV=false
INSTALL_FFMPEG=false
INSTALL_DARKNET=false
INSTALL_TASUPDATER2=false
INSTALL_TASMANAGER=false

# GET MENU CHECK BOX
for SELECT_BOX in $SELECT_BOXS; do
   case $SELECT_BOX in
      "cmake")
         INSTALL_CMAKE=true
         ;;
      "boost")
         INSTALL_BOOST=true
         ;;
      "jsoncpp")
         INSTALL_JSONCPP=true
         ;;
      "yarn")
         INSTALL_YARN=true
         ;;
      "unixODBC")
         INSTALL_ODBC=true
         ;;
      "maodbc")
         INSTALL_ODBC_MARIA=true
         ;;
      "odbccpp")
         INSTALL_ODBCCPP=true
         ;;
      "mariaDB")
         INSTALL_MARIA=true
         ;;
      "redis++")
         INSTALL_REDIS_PLUS_PLUS=true
         ;;
      "archive")
         INSTALL_LIBARCHIVE=true
         ;;
      "websocketpp")
         INSTALL_WEBSOCKETPP=true
         ;;
      "mqtt")
         INSTALL_MQTT=true
         ;;
      "zipper")
         INSTALL_ZIPPER=true
         ;;
      "cuda")
         INSTALL_CUDA=true
         ;;
      "cudnn")
         INSTALL_CUDNN=true
         ;;
      "tensorrt")
         INSTALL_TENSORRT=true
         ;;
      "trtversion")
         INSTALL_TENSORRT_VERSION=true
         ;;
      "opencv")
         INSTALL_OPENCV=true
         ;;
      "ffmpeg")
         INSTALL_FFMPEG=true
         ;;
      "darknet")
         INSTALL_DARKNET=true
         ;;
      "tasupdater2")
         INSTALL_TASUPDATER2=true
         ;;
      "tasmanager")
         INSTALL_TASMANAGER=true
         ;;
      *)
         echo "Unsupported item $CHOICE!" >&2
         exit 1
         ;;
   esac
done

# RESULT
echo "=libraries=============exist, install====="
echo " cmake            :    $EXIST_CMAKE, $INSTALL_CMAKE"
echo " boost            :    $EXIST_BOOST, $INSTALL_BOOST"
echo " jsoncpp          :    $EXIST_JSONCPP, $INSTALL_JSONCPP"
echo " yarn             :    $EXIST_YARN, $INSTALL_YARN"
echo " unixODBC         :    $EXIST_ODBC, $INSTALL_ODBC"
echo " maodbc           :    $EXIST_ODBC_MARIA, $INSTALL_ODBC_MARIA"
echo " odbccpp          :    $EXIST_ODBCCPP, $INSTALL_ODBCCPP"
echo " mariaDB          :    $EXIST_MARIA, $INSTALL_MARIA"
echo " redis++          :    $EXIST_REDIS_PLUS_PLUS, $INSTALL_REDIS_PLUS_PLUS"
echo " archive          :    $EXIST_LIBARCHIVE, $INSTALL_LIBARCHIVE"
echo " websocketpp      :    $EXIST_WEBSOCKETPP, $INSTALL_WEBSOCKETPP"
echo " mqtt             :    $EXIST_MQTT, $INSTALL_MQTT"
echo " zipper           :    $EXIST_ZIPPER, $INSTALL_ZIPPER"
echo " cuda             :    $EXIST_CUDA, $INSTALL_CUDA"
echo " cudnn            :    $EXIST_CUDNN, $INSTALL_CUDNN"
echo " tensorrt         :    $EXIST_TENSORRT, $INSTALL_TENSORRT"
echo " trtversion       :    $EXIST_TENSORRT_VERSION, $INSTALL_TENSORRT_VERSION"
echo " ffmpeg           :    $EXIST_FFMPEG, $INSTALL_FFMPEG"
echo " opencv           :    $EXIST_OPENCV, $INSTALL_OPENCV"
echo " darknet          :    $EXIST_DARKNET, $INSTALL_DARKNET"
echo " tasupdater2      :    $EXIST_TASUPDATER2, $INSTALL_TASUPDATER2"
echo " tasmanager       :    $EXIST_TASMANAGER, $INSTALL_TASMANAGER"
echo "=========================================="

# APT RESET
if [ $ENABLE_APT_RESET == true ]; then
    echo "Enable --apt-reset option. try reset apt configure & set kakao apt server"
    dpkg -S apt | grep source.list
    cp /usr/share/doc/apt/examples/sources.list /etc/apt/sources.list
    sed -i 's/kr.archive.ubuntu.com/mirror.kakao.com/g' /etc/apt/sources.list
fi

# Install Common Package
echo -e "deb http://archive.ubuntu.com/ubuntu focal universe" >> /etc/apt/sources.list
sudo add-apt-repository ppa:rock-core/qt4 -y
apt update -y
apt upgrade -y
apt install -y git gedit vim pkg-config wget linux-image-generic build-essential unzip curl gcc g++ make apport net-tools lm-sensors gdb
apt install -y run-one ntp ssh sshpass samba minicom iftop
apt install -y libva-dev libvdpau-dev libgtk2.0-dev libgl1-mesa-glx libssl-dev libqt4-dev libjpeg-dev libtiff5-dev libpng-dev libgtk-3-dev
apt install -y yasm nasm automake-1.15 software-properties-common autoconf meson libdrm-dev libva-dev libtool vainfo libpciaccess-dev zlib1g-dev
apt install -y gstreamer1.0-tools gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav

if ! [ -d ${INSTALL_PREFIX_PARENT} ]; then
   mkdir ${INSTALL_PREFIX_PARENT}
fi

if ! [ -d ${INSTALL_PREFIX} ]; then
   mkdir ${INSTALL_PREFIX}
fi

if ! [ -d ${INSTALL_PREFIX}/lib ]; then
   mkdir ${INSTALL_PREFIX}/lib
fi

if ! [ -d ${INSTALL_PREFIX}/include ]; then
   mkdir ${INSTALL_PREFIX}/include
fi

if ! [ -d ${INSTALL_PREFIX}/bin ]; then
   mkdir ${INSTALL_PREFIX}/bin
fi

# Define GIT_INSTALL
function GIT_INSTALL() {
   IS_INSTALL=$1
   REPO_NAME=$2

   if [ $IS_INSTALL == true ]; then
      if [ -z $GIT_ID ] || [ -z $GIT_PASSWORD ]; then
         echo "$REPO_NAME install fail, please check git id, password (--id, --password)"
         exit 1
      fi

      if ! [ -d $REPO_NAME ]; then
         git clone https://$GIT_ID:$GIT_PASSWORD@bitbucket.org/laon-road/$REPO_NAME.git
      fi

      if ! [ -d $REPO_NAME ]; then
         echo "$REPO_NAME install fail, not found $REPO_NAME"
         exit 1
      fi

      cd $REPO_NAME

      # unixODBC
      if [ $REPO_NAME == "unixodbc-2.3.7" ]; then
         ./configure
         make -j ${nporc}
         make install
      fi

      if ! [ $REPO_NAME == "unixodbc-2.3.7" ]; then
        chmod +x install.sh
        ./install.sh $INSTALL_PREFIX $ENABLE_GPU    #ffmpeg, opencv에서 ENABLE_GPU 옵션 사용
        if [ $? -eq 1 ]; then
            echo "Error : $REPO_NAME install failed"
            exit 1
        fi
      fi

      cd ..
      rm -r $REPO_NAME
      echo "$REPO_NAME is Installed."
   fi
}

GIT_INSTALL $INSTALL_CMAKE "cmake-3.16.2"
GIT_INSTALL $INSTALL_BOOST "boost-1.74.0"
GIT_INSTALL $INSTALL_JSONCPP "jsoncpp"
GIT_INSTALL $INSTALL_ODBC "unixodbc-2.3.7"
GIT_INSTALL $INSTALL_ODBCCPP "odbccpp"
GIT_INSTALL $INSTALL_ODBC_MARIA "maodbc-3.1.10"
GIT_INSTALL $INSTALL_MARIA "mariadb-10.5"
GIT_INSTALL $INSTALL_REDIS_PLUS_PLUS "redis-plus-plus"
GIT_INSTALL $INSTALL_LIBARCHIVE "libarchive"
GIT_INSTALL $INSTALL_WEBSOCKETPP "websocketpp"
GIT_INSTALL $INSTALL_MQTT "paho.mqtt"
GIT_INSTALL $INSTALL_ZIPPER "zipper"
GIT_INSTALL $INSTALL_TASUPDATER2 "tasupdater2"
GIT_INSTALL $INSTALL_TASMANAGER "tasmanager"

# Install Yarn
if [ $INSTALL_YARN == true ]; then
   echo "deb https://dl.yarnpkg.com/debian/ stable main" | tee /etc/apt/sources.list.d/yarn.list
   curl -sS https://dl.yarnpkg.com/debian/pubkey.gpg | apt-key add -
   curl -sL https://deb.nodesource.com/setup_16.x | sudo -E bash -
   apt update -y
   apt install -y nodejs yarn chromium-browser
   echo "Installed yarn"
fi

# Install CUDA
if [ $INSTALL_CUDA == true ]; then
   if ! [ -f $CUDA_FILE ]; then
      echo "not found cuda run file"
      exit 1
   fi
   ./$CUDA_FILE --silent --driver --run-nvidia-xconfig
   echo "/usr/local/cuda/lib64" > /etc/ld.so.conf.d/cuda.conf
   ldconfig
fi

# Install CUDNN
if [ $INSTALL_CUDNN == true ]; then
   if ! [ -d /usr/local/cuda ]; then
      echo "cudnn install fail, not found CUDA directory"
      exit 1
   fi
   if ! [ -f $CUDNN_FILE ]; then
      echo "cudnn install fail, not found cudnn tar file"
      exit 1
   fi
   tar -zxf $CUDNN_FILE
   cp -a cuda/include/cudnn* /usr/local/cuda/include
   cp -a cuda/lib64/libcudnn* /usr/local/cuda/lib64
   chmod a+r /usr/local/cuda/lib64/libcudnn*
fi

# Install TensorRT
if [ $INSTALL_TENSORRT == true ]; then
   if ! [ -d /usr/local/cuda ]; then
      echo "tensorrt install fail, not found CUDA directory"
      exit 1
   fi
   if ! [ -f $TENSORRT_FILE ]; then
      echo "tensorrt install fail, not found tensorrt tar file"
      exit 1
   fi

   if [ -d TensorRT ]; then
      rm -r TensorRT
   fi
   mkdir TensorRT

   if ! [ -d ${INSTALL_PREFIX}/include/tensorrt ]; then
      mkdir ${INSTALL_PREFIX}/include/tensorrt
   fi

   echo "TensorRT file : $TENSORRT_FILE"
   TENSORRT_ARCH=$(uname -m)
   tar -zxf $TENSORRT_FILE -C TensorRT --strip-component=1
   cp -r TensorRT/include ${INSTALL_PREFIX}/include/tensorrt/
   cp -a TensorRT/targets/${TENSORRT_ARCH}-linux-gnu/lib/* ${INSTALL_PREFIX}/lib/
   cp -a TensorRT/targets/${TENSORRT_ARCH}-linux-gnu/include/* ${INSTALL_PREFIX}/include/tensorrt
   cp -a TensorRT/targets/${TENSORRT_ARCH}-linux-gnu/samples/common/* ${INSTALL_PREFIX}/include/tensorrt/
   rm -r TensorRT
fi

GIT_INSTALL $INSTALL_TENSORRT_VERSION "get-trt-version"
GIT_INSTALL $INSTALL_FFMPEG "ffmpeg"
GIT_INSTALL $INSTALL_OPENCV "opencv-4.5.0"
GIT_INSTALL $INSTALL_DARKNET "darknet"