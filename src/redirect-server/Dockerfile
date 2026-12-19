FROM registry.suse.com/bci/python:3.14

# The BCI image is rebuilt less often than SUSE publishes security fixes, which an image scan reports.
# uses dist-upgrade, because the SLE_BCI repository has no patch data for zypper patch, and the definition scan reads zypper update as a refresh with no install,
# and keeps it to newer versions of the same vendor, which is what an update installs
RUN zypper --non-interactive dist-upgrade --no-allow-downgrade --no-allow-vendor-change \
  && zypper clean --all

WORKDIR /app

COPY main.py /app/

EXPOSE 8080

ENV REDIRECT_URL=http://default.url

# runs as a user without privileges, named by uid because the image has no such user and a Kubernetes pod with runAsNonRoot checks a uid
USER 65532

CMD ["python3", "main.py"]
