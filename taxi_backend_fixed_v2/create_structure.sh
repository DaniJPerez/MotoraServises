#!/bin/bash
# Create full project structure

BASE="taxi_platform"

mkdir -p $BASE/{config,apps}
mkdir -p $BASE/config

# Domain Layer
mkdir -p $BASE/domain/{entities,value_objects,services,exceptions}

# Application Layer
mkdir -p $BASE/application/{use_cases,ports,dtos}
mkdir -p $BASE/application/use_cases/{auth,ride,driver,payment,rating}

# Infrastructure Layer
mkdir -p $BASE/infrastructure/{orm,repositories,external,authentication}
mkdir -p $BASE/infrastructure/external/{notifications,storage,payment}

# Interface Layer (API)
mkdir -p $BASE/interfaces/{api,serializers,urls}
mkdir -p $BASE/interfaces/api/{auth,ride,driver,payment,rating,admin}

# Apps
mkdir -p $BASE/apps/{auth_app,ride,driver,payment,rating,notification}

echo "Structure created!"
