FROM registry.suse.com/bci/python:3.14

# The BCI image is rebuilt less often than SUSE publishes security fixes, which an image scan reports.
RUN zypper --non-interactive update \
  && zypper clean --all

WORKDIR /app

COPY main.py /app/

EXPOSE 8080

ENV REDIRECT_URL=http://default.url

CMD ["python3", "main.py"]
