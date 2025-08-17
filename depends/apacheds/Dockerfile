#** Copyright (c) 2022 船山信息 chuanshaninfo.com
#OkStack is licensed under Mulan PubL v2.
#You can use this software according to the terms and conditions of the Mulan
#PubL v2. You may obtain a copy of Mulan PubL v2 at:
#         http://license.coscl.org.cn/MulanPubL-2.0
#THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
#EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
#MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
#See the Mulan PubL v2 for more details.
#

FROM openjdk:17-jre

# Install LDAP tools
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y -qq --no-install-recommends \
    ldap-utils netcat wget procps
# 
RUN rm -rf /var/lib/apt/lists/*

# Define ApacheDS version
ENV APACHEDS_VERSION=2.0.0.AM27
ENV APACHEDS_SERVICE_NAME=apacheds-2.0.0.AM28-SNAPSHOT-default

# Install ApacheDS package
# https://directory.apache.org/apacheds/download/download-linux-deb.html#verifyIntegrity
RUN wget https://archive.apache.org/dist/directory/apacheds/dist/${APACHEDS_VERSION}/apacheds-${APACHEDS_VERSION}-amd64.deb \
    -O ~/apacheds.deb

# Verify the downloaded package
RUN echo "Installing downloaded apacheds package..."
RUN dpkg -i ~/apacheds.deb || (echo "Package verification failed. Exiting." && exit 1)

# Add okstar schema
ADD schema/okstar-partitions.ldif /tmp
ADD schema/okstar-ou.ldif /tmp

# Wait for ApacheDS to start
RUN echo "Waiting for ApacheDS to start..."
RUN /etc/init.d/${APACHEDS_SERVICE_NAME} start
RUN /etc/init.d/${APACHEDS_SERVICE_NAME} status
RUN timeout 10 sh -c "while ! nc -z localhost 10389; do sleep 1; done"

# Add ldif files
RUN echo "Adding schema and partitions..."
RUN ldapadd -v -x -h localhost -p 10389 -a -f /tmp/okstar-partitions.ldif \
RUN ldapmodify -v -x -h localhost -p 10389 -a -f /tmp/okstar-ou.ldif \
RUN /etc/init.d/${APACHEDS_SERVICE_NAME} stop
RUN echo "Stop ApacheDS service..."

# Expose the default LDAP port
EXPOSE 10389

# Start ApacheDS service in the foreground
CMD ["sh", "-c", "/etc/init.d/${APACHEDS_SERVICE_NAME} console"]
