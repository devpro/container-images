FROM registry.suse.com/bci/golang:1.27 as build
COPY . /go/src
WORKDIR /go/src
RUN go build

FROM registry.suse.com/bci/bci-minimal:16.1 as run
COPY ./img /img
COPY --from=build /go/src/rancher-helloworld /rancher-helloworld
# uses a port above 1023, because the server runs as a user without the right to bind a lower one
ENV HTTP_PORT=8080
EXPOSE 8080
# runs as a user without privileges, named by uid because the minimal image has no user database and a Kubernetes pod with runAsNonRoot checks a uid
USER 65532
ENTRYPOINT ["/rancher-helloworld"]
