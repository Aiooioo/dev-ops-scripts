#!/bin/bash

CONTAINER_NAME="MY_CONTAINER_NAME"
IMAGE_NAME="MY_IMAGE_NAME"
HOST_PORT=8310
CONTAINER_PORT=8000

# ==============================================
# 处理容器部分：检查并删除指定名称的运行中容器
# ==============================================

running_container=$(docker ps --filter "name=^/$CONTAINER_NAME$" --quiet)

if [ -n "$running_container" ]; then
    echo "Container with the specified name: $CONTAINER_NAME is running. Stopping it..."

    # 停止并删除指定容器
    docker rm -f "$CONTAINER_NAME"

    if [ $? -eq 0 ]; then
        echo "Container with the specified name: $CONTAINER_NAME has been stopped and deleted successfully."
    else
        echo "Failed to stop and delete the container with the specified name: $CONTAINER_NAME."
        exit 1
    fi
else
    echo "No running container found with the specified name: $CONTAINER_NAME."
fi

# ==============================================
# 处理镜像部分：检查并删除指定名称的镜像
# ==============================================

echo "Checking docker image with the specified name: $IMAGE_NAME ..."

image_exists=$(docker images --format "{{.Repository}}:{{.Tag}}" | grep -x "$IMAGE_NAME")

if [ -n "$image_exists" ]; then
    echo "Image with the specified name: $IMAGE_NAME exists. Removing it..."

    # 删除指定镜像
    docker rmi "$IMAGE_NAME"

    if [ $? -eq 0 ]; then
        echo "Image with the specified name: $IMAGE_NAME has been removed successfully."
    else
        echo "Failed to remove the image with the specified name: $IMAGE_NAME."
        exit 1
    fi
else
    echo "No image found with the specified name: $IMAGE_NAME."
fi  

echo "Now pull the latest docker image with the specified name: $IMAGE_NAME ..."

docker pull "$IMAGE_NAME"

if [ $? -ne 0 ]; then
    echo "Failed to pull the latest image with the specified name: $IMAGE_NAME."
    exit 1
fi


echo "Restart docker container with the specified name: $IMAGE_NAME ..."

docker run -p $HOST_PORT:$CONTAINER_PORT -d --name "$CONTAINER_NAME" "$IMAGE_NAME"

exit 0