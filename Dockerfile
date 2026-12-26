# use dedicated builder image to keep final image clean/small
# install open3e from the official git repository in a venv, so that the venv can easily be copied to the final image
FROM python:3.15.3-alpine AS builder

# git is required by pip and by the open3e build itself (package data and version info are taken from git)
RUN apk add --no-cache git

# commit of the open3e release to build
ARG OPEN3E_COMMIT
RUN test -n "${OPEN3E_COMMIT}" || { echo "build arg OPEN3E_COMMIT is required"; exit 1; }

RUN python -m venv /open3e/.venv

ENV PATH="/open3e/.venv/bin:$PATH"
RUN pip install --no-cache-dir "open3e @ git+https://github.com/open3e/open3e.git@${OPEN3E_COMMIT}"


FROM python:3.15.3-alpine

COPY --from=builder /open3e /open3e

WORKDIR /open3e-data

ENV PYTHONUNBUFFERED=1
ENV PATH="/open3e/.venv/bin:$PATH"
ENTRYPOINT ["open3e"]
