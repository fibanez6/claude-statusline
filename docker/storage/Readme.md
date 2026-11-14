
# Docker-compose


## Sm3mock

The environment variables set on the s3mock image will create the initial buckets.

You can create extra buckets while the mock is running with a PUT (with no body) to:
```
sm3mock:9090/<somebucketname>
```