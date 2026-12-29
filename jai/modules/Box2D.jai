//
// This file was auto-generated using the following command:
//
// jai generate.jai
//



B2_NULL_INDEX :: -1;

B2_ENABLE_VALIDATION :: 0;

B2_VERSION_MAJOR :: 3;

B2_VERSION_MINOR :: 2;

B2_VERSION_REVISION :: 0;

B2_HASH_INIT :: 5381;

B2_PI :: 3.14159265359;

B2_MAX_POLYGON_VERTICES :: 8;

B2_MAX_WORKERS :: 32;

B2_MAX_TASKS :: 256;

B2_GRAPH_COLOR_COUNT :: 24;

B2_MAX_WORLDS :: 128;

B2_NAME_LENGTH :: 10;

B2_MAX_ROTATION :: 0.25 * B2_PI;

B2_CONTACT_RECYCLE_COS_ANGLE :: 0.98;

B2_AABB_MARGIN_FRACTION :: 0.125;

B2_TIME_TO_SLEEP :: 0.5;

B2_MAX_RESTITUTION_ITERATIONS :: 63;

B2_DEFAULT_CATEGORY_BITS :: 1;

/// Prototype for user allocation function
/// @param size the allocation size in bytes
/// @param alignment the required alignment, guaranteed to be a power of 2
AllocFcn :: #type (size: u64, alignment: s32) -> *void #c_call;

/// Prototype for user free function
/// @param mem the memory previously allocated through `b2AllocFcn`
/// @param size the allocation size in bytes
FreeFcn :: #type (mem: *void, size: u64) -> void #c_call;

/// Prototype for the user assert callback. Return 0 to skip the debugger break.
AssertFcn :: #type (condition: *u8, fileName: *u8, lineNumber: s32) -> s32 #c_call;

/// Prototype for user log callback. Used to log warnings.
LogFcn :: #type (message: *u8) -> void #c_call;

/// This allows the user to override the allocation functions. These should be
/// set during application startup.
SetAllocator :: (allocFcn: AllocFcn, freeFcn: FreeFcn) -> void #foreign box2d "b2SetAllocator";

/// @return the total bytes allocated by Box2D
GetByteCount :: () -> s64 #foreign box2d "b2GetByteCount";

/// Override the default assert function
/// @param assertFcn a non-null assert callback
SetAssertFcn :: (assertFcn: AssertFcn) -> void #foreign box2d "b2SetAssertFcn";

/// Override the default log function
/// @param logFcn a non-null log callback
SetLogFcn :: (logFcn: LogFcn) -> void #foreign box2d "b2SetLogFcn";

/// Version numbering scheme.
/// See https://semver.org/
Version :: struct {
    /// Significant changes
    major:    s32;

    /// Incremental changes
    minor:    s32;

    /// Bug fixes
    revision: s32;
}

/// Get the current version of Box2D
GetVersion :: () -> Version #foreign box2d "b2GetVersion";

/// @return true if the library was built with BOX2D_DOUBLE_PRECISION (large world mode)
IsDoublePrecision :: () -> bool #foreign box2d "b2IsDoublePrecision";

/// @return true if the current CPU has the AVX2 instruction set.
IsAVX2Available :: () -> bool #foreign box2d "b2IsAVX2Available";

InternalAssert :: (condition: *u8, fileName: *u8, lineNumber: s32) -> s32 #foreign box2d "b2InternalAssert";

/// Get the absolute number of system ticks. The value is platform specific.
GetTicks :: () -> u64 #foreign box2d "b2GetTicks";

/// Get the milliseconds passed from an initial tick value.
GetMilliseconds :: (ticks: u64) -> float #foreign box2d "b2GetMilliseconds";

/// Get the milliseconds passed from an initial tick value. Resets the passed in
/// value to the current tick value.
GetMillisecondsAndReset :: (ticks: *u64) -> float #foreign box2d "b2GetMillisecondsAndReset";

/// Yield to be used in a busy loop.
Yield :: () -> void #foreign box2d "b2Yield";

Hash :: (hash: u32, data: *u8, count: s32) -> u32 #foreign box2d "b2Hash";

/// 2D vector
/// This can be used to represent a point or free vector
Vec2 :: struct {
    /// coordinates
    x: float;
    /// coordinates
    y: float;
}

/// Cosine and sine pair
/// This uses a custom implementation designed for cross-platform determinism
CosSin :: struct {
    /// cosine and sine
    cosine: float;
    sine:   float;
}

/// 2D rotation
/// This is similar to using a complex number for rotation
Rot :: struct {
    /// cosine and sine
    c: float;
    /// cosine and sine
    s: float;
}

/// A 2D rigid transform
Transform :: struct {
    p: Vec2;
    q: Rot;
}

/// Alias in single precision.
Pos :: Vec2;

/// Alias in single precision.
WorldTransform :: Transform;

/// A 2-by-2 Matrix
Mat22 :: struct {
    /// columns
    cx: Vec2;
    /// columns
    cy: Vec2;
}

/// Axis-aligned bounding box
AABB :: struct {
    lowerBound: Vec2;
    upperBound: Vec2;
}

/// separation = dot(normal, point) - offset
Plane :: struct {
    normal: Vec2;
    offset: float;
}

/// Low level ray cast input data
RayCastInput :: struct {
    /// Start point of the ray cast
    origin:      Vec2;

    /// Translation of the ray cast
    translation: Vec2;

    /// The maximum fraction of the translation to consider, typically 1
    maxFraction: float;
}

/// A distance proxy is used by the GJK algorithm. It encapsulates any shape.
/// You can provide between 1 and B2_MAX_POLYGON_VERTICES and a radius.
ShapeProxy :: struct {
    /// The point cloud
    points: [8] Vec2;

    /// The number of points. Must be greater than 0.
    count:  s32;

    /// The external radius of the point cloud. May be zero.
    radius: float;
}

/// Low level shape cast input in generic form. This allows casting an arbitrary point
/// cloud wrap with a radius. For example, a circle is a single point with a non-zero radius.
/// A capsule is two points with a non-zero radius. A box is four points with a zero radius.
ShapeCastInput :: struct {
    /// A generic shape
    proxy:       ShapeProxy;

    /// The translation of the shape cast
    translation: Vec2;

    /// The maximum fraction of the translation to consider, typically 1
    maxFraction: float;

    /// Allow shape cast to encroach when initially touching. This only works if the radius is greater than zero.
    canEncroach: bool;
}

/// Low level ray cast or shape-cast output data. The hit point is in the local or relative frame
/// of the input. Returns a zero fraction and normal in the case of initial overlap.
CastOutput :: struct {
    /// The surface normal at the hit point
    normal:     Vec2;

    /// The surface hit point
    point:      Vec2;

    /// The fraction of the input translation at collision
    fraction:   float;

    /// The number of iterations used
    iterations: s32;

    /// Did the cast hit?
    hit:        bool;
}

/// This is an alias in single precision.
WorldCastOutput :: CastOutput;

/// This holds the mass data computed for a shape.
MassData :: struct {
    /// The mass of the shape, usually in kilograms.
    mass:              float;

    /// The position of the shape's centroid relative to the shape's origin.
    center:            Vec2;

    /// The rotational inertia of the shape about the shape center.
    rotationalInertia: float;
}

/// A solid circle
Circle :: struct {
    /// The local center
    center: Vec2;

    /// The radius
    radius: float;
}

/// A solid capsule can be viewed as two semicircles connected
/// by a rectangle.
Capsule :: struct {
    /// Local center of the first semicircle
    center1: Vec2;

    /// Local center of the second semicircle
    center2: Vec2;

    /// The radius of the semicircles
    radius:  float;
}

/// A solid convex polygon. It is assumed that the interior of the polygon is to
/// the left of each edge.
/// Polygons have a maximum number of vertices equal to B2_MAX_POLYGON_VERTICES.
/// In most cases you should not need many vertices for a convex polygon.
/// @warning DO NOT fill this out manually, instead use a helper function like
/// b2MakePolygon or b2MakeBox.
Polygon :: struct {
    /// The polygon vertices
    vertices: [8] Vec2;

    /// The outward normal vectors of the polygon sides
    normals:  [8] Vec2;

    /// The centroid of the polygon
    centroid: Vec2;

    /// The external radius for rounded polygons
    radius:   float;

    /// The number of polygon vertices
    count:    s32;
}

/// A line segment with two-sided collision.
Segment :: struct {
    /// The first point
    point1: Vec2;

    /// The second point
    point2: Vec2;
}

/// A line segment with one-sided collision. Only collides on the right side.
/// Several of these are generated for a chain shape.
/// ghost1 -> point1 -> point2 -> ghost2
ChainSegment :: struct {
    /// The tail ghost vertex
    ghost1:  Vec2;

    /// The line segment
    segment: Segment;

    /// The head ghost vertex
    ghost2:  Vec2;

    /// The owning chain shape index (internal usage only)
    chainId: s32;
}

/// Validate ray cast input data (NaN, etc)
IsValidRay :: (input: *RayCastInput) -> bool #foreign box2d "b2IsValidRay";

/// Make a convex polygon from a convex hull. This will assert if the hull is not valid.
/// @warning Do not manually fill in the hull data, it must come directly from b2ComputeHull
MakePolygon :: (hull: *Hull, radius: float) -> Polygon #foreign box2d "b2MakePolygon";

/// Make an offset convex polygon from a convex hull. This will assert if the hull is not valid.
/// @warning Do not manually fill in the hull data, it must come directly from b2ComputeHull
MakeOffsetPolygon :: (hull: *Hull, position: Vec2, rotation: Rot) -> Polygon #foreign box2d "b2MakeOffsetPolygon";

/// Make an offset convex polygon from a convex hull. This will assert if the hull is not valid.
/// @warning Do not manually fill in the hull data, it must come directly from b2ComputeHull
MakeOffsetRoundedPolygon :: (hull: *Hull, position: Vec2, rotation: Rot, radius: float) -> Polygon #foreign box2d "b2MakeOffsetRoundedPolygon";

/// Make a square polygon, bypassing the need for a convex hull.
/// @param halfWidth the half-width
MakeSquare :: (halfWidth: float) -> Polygon #foreign box2d "b2MakeSquare";

/// Make a box (rectangle) polygon, bypassing the need for a convex hull.
/// @param halfWidth the half-width (x-axis)
/// @param halfHeight the half-height (y-axis)
MakeBox :: (halfWidth: float, halfHeight: float) -> Polygon #foreign box2d "b2MakeBox";

/// Make a rounded box, bypassing the need for a convex hull.
/// @param halfWidth the half-width (x-axis)
/// @param halfHeight the half-height (y-axis)
/// @param radius the radius of the rounded extension
MakeRoundedBox :: (halfWidth: float, halfHeight: float, radius: float) -> Polygon #foreign box2d "b2MakeRoundedBox";

/// Make an offset box, bypassing the need for a convex hull.
/// @param halfWidth the half-width (x-axis)
/// @param halfHeight the half-height (y-axis)
/// @param center the local center of the box
/// @param rotation the local rotation of the box
MakeOffsetBox :: (halfWidth: float, halfHeight: float, center: Vec2, rotation: Rot) -> Polygon #foreign box2d "b2MakeOffsetBox";

/// Make an offset rounded box, bypassing the need for a convex hull.
/// @param halfWidth the half-width (x-axis)
/// @param halfHeight the half-height (y-axis)
/// @param center the local center of the box
/// @param rotation the local rotation of the box
/// @param radius the radius of the rounded extension
MakeOffsetRoundedBox :: (halfWidth: float, halfHeight: float, center: Vec2, rotation: Rot, radius: float) -> Polygon #foreign box2d "b2MakeOffsetRoundedBox";

/// Transform a polygon. This is useful for transferring a shape from one body to another.
TransformPolygon :: (transform: Transform, polygon: *Polygon) -> Polygon #foreign box2d "b2TransformPolygon";

/// Compute mass properties of a circle
ComputeCircleMass :: (shape: *Circle, density: float) -> MassData #foreign box2d "b2ComputeCircleMass";

/// Compute mass properties of a capsule
ComputeCapsuleMass :: (shape: *Capsule, density: float) -> MassData #foreign box2d "b2ComputeCapsuleMass";

/// Compute mass properties of a polygon
ComputePolygonMass :: (shape: *Polygon, density: float) -> MassData #foreign box2d "b2ComputePolygonMass";

/// Compute the bounding box of a transformed circle
ComputeCircleAABB :: (shape: *Circle, transform: WorldTransform) -> AABB #foreign box2d "b2ComputeCircleAABB";

/// Compute the bounding box of a transformed capsule
ComputeCapsuleAABB :: (shape: *Capsule, transform: WorldTransform) -> AABB #foreign box2d "b2ComputeCapsuleAABB";

/// Compute the bounding box of a transformed polygon
ComputePolygonAABB :: (shape: *Polygon, transform: WorldTransform) -> AABB #foreign box2d "b2ComputePolygonAABB";

/// Compute the bounding box of a transformed line segment
ComputeSegmentAABB :: (shape: *Segment, transform: WorldTransform) -> AABB #foreign box2d "b2ComputeSegmentAABB";

/// Test a point for overlap with a circle in local space
PointInCircle :: (shape: *Circle, point: Vec2) -> bool #foreign box2d "b2PointInCircle";

/// Test a point for overlap with a capsule in local space
PointInCapsule :: (shape: *Capsule, point: Vec2) -> bool #foreign box2d "b2PointInCapsule";

/// Test a point for overlap with a convex polygon in local space
PointInPolygon :: (shape: *Polygon, point: Vec2) -> bool #foreign box2d "b2PointInPolygon";

/// Ray cast versus circle shape in local space.
RayCastCircle :: (shape: *Circle, input: *RayCastInput) -> CastOutput #foreign box2d "b2RayCastCircle";

/// Ray cast versus capsule shape in local space.
RayCastCapsule :: (shape: *Capsule, input: *RayCastInput) -> CastOutput #foreign box2d "b2RayCastCapsule";

/// Ray cast versus segment shape in local space. Optionally treat the segment as one-sided with hits from
/// the left side being treated as a miss.
RayCastSegment :: (shape: *Segment, input: *RayCastInput, oneSided: bool) -> CastOutput #foreign box2d "b2RayCastSegment";

/// Ray cast versus polygon shape in local space.
RayCastPolygon :: (shape: *Polygon, input: *RayCastInput) -> CastOutput #foreign box2d "b2RayCastPolygon";

/// Shape cast versus a circle.
ShapeCastCircle :: (shape: *Circle, input: *ShapeCastInput) -> CastOutput #foreign box2d "b2ShapeCastCircle";

/// Shape cast versus a capsule.
ShapeCastCapsule :: (shape: *Capsule, input: *ShapeCastInput) -> CastOutput #foreign box2d "b2ShapeCastCapsule";

/// Shape cast versus a line segment.
ShapeCastSegment :: (shape: *Segment, input: *ShapeCastInput) -> CastOutput #foreign box2d "b2ShapeCastSegment";

/// Shape cast versus a convex polygon.
ShapeCastPolygon :: (shape: *Polygon, input: *ShapeCastInput) -> CastOutput #foreign box2d "b2ShapeCastPolygon";

/// A convex hull. Used to create convex polygons.
/// @warning Do not modify these values directly, instead use b2ComputeHull()
Hull :: struct {
    /// The final points of the hull
    points: [8] Vec2;

    /// The number of points
    count:  s32;
}

/// Compute the convex hull of a set of points. Returns an empty hull if it fails.
/// Some failure cases:
/// - all points very close together
/// - all points on a line
/// - less than 3 points
/// - more than B2_MAX_POLYGON_VERTICES points
/// This welds close points and removes collinear points.
/// @warning Do not modify a hull once it has been computed
ComputeHull :: (points: *Vec2, count: s32) -> Hull #foreign box2d "b2ComputeHull";

/// This determines if a hull is valid. Checks for:
/// - convexity
/// - collinear points
/// This is expensive and should not be called at runtime.
ValidateHull :: (hull: *Hull) -> bool #foreign box2d "b2ValidateHull";

/// Result of computing the distance between two line segments
SegmentDistanceResult :: struct {
    /// The closest point on the first segment
    closest1:        Vec2;

    /// The closest point on the second segment
    closest2:        Vec2;

    /// The barycentric coordinate on the first segment
    fraction1:       float;

    /// The barycentric coordinate on the second segment
    fraction2:       float;

    /// The squared distance between the closest points
    distanceSquared: float;
}

/// Compute the distance between two line segments, clamping at the end points if needed.
SegmentDistance :: (p1: Vec2, q1: Vec2, p2: Vec2, q2: Vec2) -> SegmentDistanceResult #foreign box2d "b2SegmentDistance";

/// Used to warm start the GJK simplex. If you call this function multiple times with nearby
/// transforms this might improve performance. Otherwise you can zero initialize this.
/// The distance cache must be initialized to zero on the first call.
/// Users should generally just zero initialize this structure for each call.
SimplexCache :: struct {
    /// The number of stored simplex points
    count:  u16;

    /// The cached simplex indices on shape A
    indexA: [3] u8;

    /// The cached simplex indices on shape B
    indexB: [3] u8;
}

/// Input for b2ShapeDistance
DistanceInput :: struct {
    /// The proxy for shape A
    proxyA:    ShapeProxy;

    /// The proxy for shape B
    proxyB:    ShapeProxy;

    /// Transform of shape B in shape A's frame, the relative pose B in A
    /// (b2InvMulTransforms( worldA, worldB )). The query is origin independent and runs in frame A.
    transform: Transform;

    /// Should the proxy radius be considered?
    useRadii:  bool;
}

/// Output for b2ShapeDistance
DistanceOutput :: struct {
    pointA:       Vec2; ///< Closest point on shapeA, in shape A's frame
    pointB:       Vec2; ///< Closest point on shapeB, in shape A's frame
    normal:       Vec2; ///< A to B normal in shape A's frame. Invalid if distance is zero.
    distance:     float; ///< The final distance, zero if overlapped
    iterations:   s32; ///< Number of GJK iterations used
    simplexCount: s32; ///< The number of simplexes stored in the simplex array
}

/// Simplex vertex for debugging the GJK algorithm
SimplexVertex :: struct {
    wA:     Vec2; ///< support point in proxyA
    wB:     Vec2; ///< support point in proxyB
    w:      Vec2; ///< wB - wA
    a:      float; ///< barycentric coordinate for closest point
    indexA: s32; ///< wA index
    indexB: s32; ///< wB index
}

/// Simplex from the GJK algorithm
Simplex :: struct {
    v1:    SimplexVertex; ///< vertices
    v2:    SimplexVertex; ///< vertices
    v3:    SimplexVertex; ///< vertices
    count: s32; ///< number of valid vertices
}

/// Compute the closest points between two shapes represented as point clouds.
/// b2SimplexCache cache is input/output. On the first call set b2SimplexCache.count to zero.
/// The underlying GJK algorithm may be debugged by passing in debug simplexes and capacity. You may pass in NULL and 0 for these.
ShapeDistance :: (input: *DistanceInput, cache: *SimplexCache, simplexes: *Simplex, simplexCapacity: s32) -> DistanceOutput #foreign box2d "b2ShapeDistance";

/// Input parameters for b2ShapeCast
ShapeCastPairInput :: struct {
    proxyA:       ShapeProxy; ///< The proxy for shape A
    proxyB:       ShapeProxy; ///< The proxy for shape B
    transform:    Transform; ///< Transform of shape B in shape A's frame, the relative pose B in A
    translationB: Vec2; ///< The translation of shape B, in A's frame
    maxFraction:  float; ///< The fraction of the translation to consider, typically 1
    canEncroach:  bool; ///< Allows shapes with a radius to move slightly closer if already touching
}

/// Perform a linear shape cast of shape B moving and shape A fixed. Determines the hit point, normal, and translation fraction.
/// The query runs in frame A, so the hit point and normal are returned in frame A. Initially touching shapes are a miss.
ShapeCast :: (input: *ShapeCastPairInput) -> CastOutput #foreign box2d "b2ShapeCast";

/// Make a proxy for use in overlap, shape cast, and related functions. This is a deep copy of the points.
MakeProxy :: (points: *Vec2, count: s32, radius: float) -> ShapeProxy #foreign box2d "b2MakeProxy";

/// Make a proxy with a transform. This is a deep copy of the points.
MakeOffsetProxy :: (points: *Vec2, count: s32, radius: float, position: Vec2, rotation: Rot) -> ShapeProxy #foreign box2d "b2MakeOffsetProxy";

/// This describes the motion of a body/shape for TOI computation. Shapes are defined with respect to the body origin,
/// which may not coincide with the center of mass. However, to support dynamics we must interpolate the center of mass
/// position.
Sweep :: struct {
    localCenter: Vec2; ///< Local center of mass position
    c1:          Vec2; ///< Starting center of mass world position
    c2:          Vec2; ///< Ending center of mass world position
    q1:          Rot; ///< Starting world rotation
    q2:          Rot; ///< Ending world rotation
}

/// Evaluate the transform sweep at a specific time.
GetSweepTransform :: (sweep: *Sweep, time: float) -> Transform #foreign box2d "b2GetSweepTransform";

/// Time of impact input
TOIInput :: struct {
    proxyA:      ShapeProxy; ///< The proxy for shape A
    proxyB:      ShapeProxy; ///< The proxy for shape B
    sweepA:      Sweep; ///< The movement of shape A
    sweepB:      Sweep; ///< The movement of shape B
    maxFraction: float; ///< Defines the sweep interval [0, maxFraction]
}

/// Describes the TOI output
TOIState :: enum s32 {
    Unknown    :: 0;
    Failed     :: 1;
    Overlapped :: 2;
    Hit        :: 3;
    Separated  :: 4;

    b2_toiStateUnknown    :: Unknown;
    b2_toiStateFailed     :: Failed;
    b2_toiStateOverlapped :: Overlapped;
    b2_toiStateHit        :: Hit;
    b2_toiStateSeparated  :: Separated;
}

/// Time of impact output
TOIOutput :: struct {
    /// The type of result
    state:    TOIState;

    /// The hit point
    point:    Vec2;

    /// The hit normal
    normal:   Vec2;

    /// The sweep time of the collision
    fraction: float;
}

/// Compute the upper bound on time before two shapes penetrate. Time is represented as
/// a fraction between [0,tMax]. This uses a swept separating axis and may miss some intermediate,
/// non-tunneling collisions. If you change the time interval, you should call this function
/// again.
TimeOfImpact :: (input: *TOIInput) -> TOIOutput #foreign box2d "b2TimeOfImpact";

/// A manifold point is a contact point belonging to a contact manifold.
/// It holds details related to the geometry and dynamics of the contact points.
/// Box2D uses speculative collision so some contact points may be separated.
/// You may use the totalNormalImpulse to determine if there was an interaction during
/// the time step.
ManifoldPoint :: struct {
    /// Location of the contact point relative to bodyA's center of mass in world space.
    /// This can be converted to a world point using:
    /// b2Pos worldPointA = b2OffsetPos(b2Body_GetWorldCenter(myBodyIdA), anchorA);
    /// @note When used internally to the Box2D solver, this is relative to the body center of mass.
    anchorA:            Vec2;

    /// Location of the contact point relative to bodyB's center of mass in world space.
    /// This can be converted to a world point using:
    /// b2Pos worldPointB = b2OffsetPos(b2Body_GetWorldCenter(myBodyIdB), anchorB);
    /// @note When used internally to the Box2D solver, this is relative to the body center of mass.
    anchorB:            Vec2;

    /// The separation of the contact point, negative if penetrating
    separation:         float;

    /// The impulse along the manifold normal vector.
    normalImpulse:      float;

    /// The friction impulse
    tangentImpulse:     float;

    /// The total normal impulse applied across sub-stepping and restitution. This is important
    /// to identify speculative contact points that had an interaction in the time step.
    /// This includes the warm starting impulse, the sub-step delta impulse, and the restitution
    /// impulse.
    totalNormalImpulse: float;

    /// Relative normal velocity pre-solve. Negative when approaching. This is only
    /// computed if hit events are enabled. It may be computed otherwise as a side effect
    /// of SIMD bundling, but that is not guaranteed.
    normalVelocity:     float;

    /// Cached separation used for contact recycling
    baseSeparation:     float;

    /// Uniquely identifies a contact point between two shapes
    id:                 u16;

    /// Did this contact point exist the previous step?
    persisted:          bool;
}

/// A contact manifold describes the contact points between colliding shapes.
/// @note Box2D uses speculative collision so some contact points may be separated.
Manifold :: struct {
    /// The unit normal vector in world space, points from shape A to bodyB
    normal:         Vec2;

    /// Angular impulse applied for rolling resistance. N * m * s = kg * m^2 / s
    rollingImpulse: float;

    /// The manifold points, up to two are possible in 2D
    points:         [2] ManifoldPoint;

    /// The number of contacts points, will be 0, 1, or 2
    pointCount:     s32;
}

/// Contact manifold point in local coordinates (frame A).
LocalManifoldPoint :: struct {
    /// Contact point in frame A
    point:      Vec2;

    /// The separation of the contact point, negative if penetrating. May be positive or negative.
    separation: float;

    /// Uniquely identifies a contact point between two shapes
    id:         u16;
}

/// Contact manifold in local coordinates (frame A).
LocalManifold :: struct {
    /// The unit normal vector in frame A, points from shape A to shape B
    normal:     Vec2;

    /// The manifold points, up to two are possible in 2D
    points:     [2] LocalManifoldPoint;

    /// The number of contacts points, will be 0, 1, or 2
    pointCount: s32;
}

/// Compute the contact manifold between two circles
CollideCircles :: (circleA: *Circle, circleB: *Circle, xf: Transform) -> LocalManifold #foreign box2d "b2CollideCircles";

/// Compute the contact manifold between a capsule and circle
CollideCapsuleAndCircle :: (capsuleA: *Capsule, circleB: *Circle, xf: Transform) -> LocalManifold #foreign box2d "b2CollideCapsuleAndCircle";

/// Compute the contact manifold between an segment and a circle
CollideSegmentAndCircle :: (segmentA: *Segment, circleB: *Circle, xf: Transform) -> LocalManifold #foreign box2d "b2CollideSegmentAndCircle";

/// Compute the contact manifold between a polygon and a circle
CollidePolygonAndCircle :: (polygonA: *Polygon, circleB: *Circle, xf: Transform) -> LocalManifold #foreign box2d "b2CollidePolygonAndCircle";

/// Compute the contact manifold between a capsule and circle
CollideCapsules :: (capsuleA: *Capsule, capsuleB: *Capsule, xf: Transform) -> LocalManifold #foreign box2d "b2CollideCapsules";

/// Compute the contact manifold between an segment and a capsule
CollideSegmentAndCapsule :: (segmentA: *Segment, capsuleB: *Capsule, xf: Transform) -> LocalManifold #foreign box2d "b2CollideSegmentAndCapsule";

/// Compute the contact manifold between a polygon and capsule
CollidePolygonAndCapsule :: (polygonA: *Polygon, capsuleB: *Capsule, xf: Transform) -> LocalManifold #foreign box2d "b2CollidePolygonAndCapsule";

/// Compute the contact manifold between two polygons
CollidePolygons :: (polygonA: *Polygon, polygonB: *Polygon, xf: Transform) -> LocalManifold #foreign box2d "b2CollidePolygons";

/// Compute the contact manifold between an segment and a polygon
CollideSegmentAndPolygon :: (segmentA: *Segment, polygonB: *Polygon, xf: Transform) -> LocalManifold #foreign box2d "b2CollideSegmentAndPolygon";

/// Compute the contact manifold between a chain segment and a circle
CollideChainSegmentAndCircle :: (segmentA: *ChainSegment, circleB: *Circle, xf: Transform) -> LocalManifold #foreign box2d "b2CollideChainSegmentAndCircle";

/// Compute the contact manifold between a chain segment and a capsule
CollideChainSegmentAndCapsule :: (segmentA: *ChainSegment, capsuleB: *Capsule, xf: Transform, cache: *SimplexCache) -> LocalManifold #foreign box2d "b2CollideChainSegmentAndCapsule";

/// Compute the contact manifold between a chain segment and a rounded polygon
CollideChainSegmentAndPolygon :: (segmentA: *ChainSegment, polygonB: *Polygon, xf: Transform, cache: *SimplexCache) -> LocalManifold #foreign box2d "b2CollideChainSegmentAndPolygon";

/// A node in the dynamic tree. Siblings sit together at an even index so two nodes fit in
/// a 64 byte cache line. The root is at index zero and index one always empty.
TreeNode :: struct {
    /// The node bounding box
    aabb:      AABB;

    /// In 3D this space is used by the AABB z components.
    padding:   u64;

    /// bit 31 : 1 for leaf node
    /// bit 30 : 1 for moved flag
    /// bits 0-29 : index of the sibling pair node or the proxy id for a leaf
    flagIndex: u32;

    union {
        /// The height of an internal node. A leaf has zero height.
        height:     s32;

        /// The shape index for a leaf. Truncated from proxy user data.
        shapeIndex: s32;
    }
}

/// Separate storage for tree leaves.
TreeProxy :: struct {
    /// User data is an index instead of void* because it is used internally as a shape index.
    userData:     u64;

    /// Category bits for collision filtering.
    categoryBits: u64;

    /// The leaf node. B2_NULL_INDEX for a free proxy.
    node:         s32;

    /// Next free proxy.
    next:         s32;
}

/// The dynamic tree structure. This should be considered private data.
/// It is placed here for performance reasons.
DynamicTree :: struct {
    /// Array of nodes. The root is at index zero and index 1 is empty.
    // Otherwise siblings are paired at even indices. Has holes for free node pairs.
    nodes:           *TreeNode;

    /// Parent index per node. The free list is interweaved.
    parents:         *s32;

    /// Proxy data split from node array as cold data.
    proxies:         *TreeProxy;

    /// Every allocated node has a lower index than this.
    nodeEnd:         s32;

    /// The allocated node space
    nodeCapacity:    s32;

    /// Free pairs below nodeEnd
    pairFreeList:    s32;

    /// Number of proxies created
    proxyCount:      s32;

    /// The allocated proxy space
    proxyCapacity:   s32;

    /// Proxy free list
    proxyFreeList:   s32;

    /// Array of nodes for rebuild.
    swapNodes:       *TreeNode;

    /// Leaf indices for rebuild
    leafIndices:     *s32;

    /// Leaves for the rebuild. May represent a proxy or a retained subtree.
    leafNodes:       *TreeNode;

    /// Leaf bounding boxes for rebuild
    leafBoxes:       *AABB;

    /// Leaf bounding box centers for rebuild
    leafCenters:     *Vec2;

    /// Bins for sorting during rebuild
    binIndices:      *s32;

    /// Allocated space for rebuilding
    rebuildCapacity: s32;

    /// Rebuild orders the nodes so the children follow parents. Cache friendly for queries
    /// and refitting. The order can be disrupted by proxy creation.
    dfsOrdered:      bool;
}

/// These are performance results returned by dynamic tree queries.
TreeStats :: struct {
    /// Number of internal nodes visited during the query
    nodeVisits: s32;

    /// Number of leaf nodes visited during the query
    leafVisits: s32;
}

/// Constructing the tree initializes the node pool.
CreateDynamicTree :: (proxyCapacity: s32) -> DynamicTree #foreign box2d "b2CreateDynamicTree";

/// Destroy the tree, freeing the node pool.
DestroyDynamicTree :: (tree: *DynamicTree) -> void #foreign box2d "b2DestroyDynamicTree";

/// Create a proxy. Provide an AABB and a userData value.
CreateTreeProxy :: (tree: *DynamicTree, aabb: AABB, categoryBits: u64, userData: u64) -> s32 #foreign box2d "b2CreateTreeProxy";

/// Destroy a proxy. This asserts if the id is invalid.
DestroyTreeProxy :: (tree: *DynamicTree, proxyId: s32) -> void #foreign box2d "b2DestroyTreeProxy";

/// Move a proxy to a new AABB by removing and reinserting into the tree.
DynamicTree_MoveProxy :: (tree: *DynamicTree, proxyId: s32, aabb: AABB) -> void #foreign box2d "b2DynamicTree_MoveProxy";

/// Modify the category bits on a proxy.
DynamicTree_SetCategoryBits :: (tree: *DynamicTree, proxyId: s32, categoryBits: u64) -> void #foreign box2d "b2DynamicTree_SetCategoryBits";

/// Get the category bits on a proxy.
DynamicTree_GetCategoryBits :: (tree: *DynamicTree, proxyId: s32) -> u64 #foreign box2d "b2DynamicTree_GetCategoryBits";

/// This function receives proxies found in the AABB query.
/// @return true if the query should continue
TreeQueryCallbackFcn :: #type (proxyId: s32, userData: u64, _context: *void) -> bool #c_call;

/// Query an AABB for overlapping proxies. The callback class is called for each proxy that overlaps the supplied AABB.
///	@return performance data
DynamicTree_Query :: (tree: *DynamicTree, aabb: AABB, maskBits: u64, callback: TreeQueryCallbackFcn, _context: *void) -> TreeStats #foreign box2d "b2DynamicTree_Query";

/// Query an AABB for overlapping proxies. The callback class is called for each proxy that overlaps the supplied AABB.
/// No filtering is performed.
///	@return performance data
DynamicTree_QueryAll :: (tree: *DynamicTree, aabb: AABB, callback: TreeQueryCallbackFcn, _context: *void) -> TreeStats #foreign box2d "b2DynamicTree_QueryAll";

/// This function receives clipped ray cast input for a proxy. The function
/// returns the new ray fraction.
/// - return a value of 0 to terminate the ray cast
/// - return a value less than input->maxFraction to clip the ray
/// - return a value of input->maxFraction to continue the ray cast without clipping
TreeRayCastCallbackFcn :: #type (input: *RayCastInput, proxyId: s32, userData: u64, _context: *void) -> float #c_call;

/// Ray cast against the proxies in the tree. This relies on the callback
/// to perform a exact ray cast in the case were the proxy contains a shape.
/// The callback also performs the any collision filtering. This has performance
/// roughly equal to k * log(n), where k is the number of collisions and n is the
/// number of proxies in the tree.
/// Bit-wise filtering using mask bits can greatly improve performance in some scenarios.
///	However, this filtering may be approximate, so the user should still apply filtering to results.
/// @param tree the dynamic tree to ray cast
/// @param input the ray cast input data. The ray extends from p1 to p1 + maxFraction * (p2 - p1)
/// @param maskBits mask bit hint: `bool accept = (maskBits & node->categoryBits) != 0;`
/// @param callback a callback class that is called for each proxy that is hit by the ray
/// @param context user context that is passed to the callback
///	@return performance data
DynamicTree_CastRay :: (tree: *DynamicTree, input: *RayCastInput, maskBits: u64, callback: TreeRayCastCallbackFcn, _context: *void) -> TreeStats #foreign box2d "b2DynamicTree_CastRay";

/// Input for casting an AABB through a dynamic tree
BoxCastInput :: struct {
    /// The AABB to cast, in the tree's frame.
    box:         AABB;

    /// The sweep translation.
    translation: Vec2;

    /// The maximum fraction of the translation to consider, typically 1.
    maxFraction: float;
}

/// This function receives clipped AABB cast input for a proxy. The function
/// returns the new cast fraction.
/// - return a value of 0 to terminate the cast
/// - return a value less than input->maxFraction to clip the cast
/// - return a value of input->maxFraction to continue the cast without clipping
TreeBoxCastCallbackFcn :: #type (input: *BoxCastInput, proxyId: s32, userData: u64, _context: *void) -> float #c_call;

/// Cast a swept AABB through the tree. This has performance roughly equal to k * log(n),
/// where k is the number of collisions and n is the number of proxies in the tree.
/// @param tree the dynamic tree to cast through
/// @param input the AABB cast input. The box sweeps from its origin to origin + maxFraction * translation.
/// @param maskBits filter bits: `bool accept = (maskBits & node->categoryBits) != 0;`
/// @param callback a callback that is called for each proxy the swept box may hit
/// @param context user context that is passed to the callback
///	@return performance data
DynamicTree_CastBox :: (tree: *DynamicTree, input: *BoxCastInput, maskBits: u64, callback: TreeBoxCastCallbackFcn, _context: *void) -> TreeStats #foreign box2d "b2DynamicTree_CastBox";

/// Get the height of the binary tree.
DynamicTree_GetHeight :: (tree: *DynamicTree) -> s32 #foreign box2d "b2DynamicTree_GetHeight";

/// Get the ratio of the sum of the internal node areas to the root area.
DynamicTree_GetAreaRatio :: (tree: *DynamicTree) -> float #foreign box2d "b2DynamicTree_GetAreaRatio";

/// Get the bounding box that contains the entire tree
DynamicTree_GetRootBounds :: (tree: *DynamicTree) -> AABB #foreign box2d "b2DynamicTree_GetRootBounds";

/// Get the number of proxies created
DynamicTree_GetProxyCount :: (tree: *DynamicTree) -> s32 #foreign box2d "b2DynamicTree_GetProxyCount";

/// Get the number of bytes used by this tree
DynamicTree_GetByteCount :: (tree: *DynamicTree) -> s32 #foreign box2d "b2DynamicTree_GetByteCount";

/// Get proxy user data
DynamicTree_GetUserData :: (tree: *DynamicTree, proxyId: s32) -> u64 #foreign box2d "b2DynamicTree_GetUserData";

/// Get the AABB of a proxy
DynamicTree_GetAABB :: (tree: *DynamicTree, proxyId: s32) -> AABB #foreign box2d "b2DynamicTree_GetAABB";

/// Validate the tree.
DynamicTree_Validate :: (tree: *DynamicTree) -> void #foreign box2d "b2DynamicTree_Validate";

/// These are the collision planes returned from b2World_CollideMover.
/// The plane and point are relative to the query origin, matching the mover capsule.
PlaneResult :: struct {
    /// The collision plane between the mover and a convex shape
    plane: Plane;

    // The collision point on the shape.
    point: Vec2;

    /// Did the collision register a hit? If not this plane should be ignored.
    hit:   bool;
}

/// These are collision planes that can be fed to b2SolvePlanes. Normally
/// this is assembled by the user from plane results in b2PlaneResult.
CollisionPlane :: struct {
    /// The collision plane between the mover and some shape.
    plane:        Plane;

    /// Setting this to FLT_MAX makes the plane as rigid as possible. Lower values can
    /// make the plane collision soft. Usually in meters.
    pushLimit:    float;

    /// The push on the mover determined by b2SolvePlanes. Usually in meters.
    push:         float;

    /// Indicates if b2ClipVector should clip against this plane. Should be false for soft collision.
    clipVelocity: bool;
}

/// Result returned by b2SolvePlanes.
PlaneSolverResult :: struct {
    /// The final relative translation.
    delta:          Vec2;

    /// The number of iterations used by the plane solver. For diagnostics.
    iterationCount: s32;
}

/// Solves the position of a mover that satisfies the given collision planes.
/// @param targetDelta the desired translation from the position used to generate the collision planes
/// @param planes the collision planes
/// @param count the number of collision planes
SolvePlanes :: (targetDelta: Vec2, planes: *CollisionPlane, count: s32) -> PlaneSolverResult #foreign box2d "b2SolvePlanes";

/// Clips the velocity against the given collision planes. Planes with zero push or clipVelocity
/// set to false are skipped.
ClipVector :: (vector: Vec2, planes: *CollisionPlane, count: s32) -> Vec2 #foreign box2d "b2ClipVector";

/// Is this a valid number? Not NaN or infinity.
IsValidFloat :: (a: float) -> bool #foreign box2d "b2IsValidFloat";

/// Is this a valid vector? Not NaN or infinity.
IsValidVec2 :: (v: Vec2) -> bool #foreign box2d "b2IsValidVec2";

/// Is this a valid rotation? Not NaN or infinity. Is normalized.
IsValidRotation :: (q: Rot) -> bool #foreign box2d "b2IsValidRotation";

/// Is this a valid transform? Not NaN or infinity. Rotation is normalized.
IsValidTransform :: (t: Transform) -> bool #foreign box2d "b2IsValidTransform";

/// Is this a valid bounding box? Not Nan or infinity. Upper bound greater than or equal to lower bound.
IsValidAABB :: (aabb: AABB) -> bool #foreign box2d "b2IsValidAABB";

/// Is this a valid plane? Normal is a unit vector. Not Nan or infinity.
IsValidPlane :: (a: Plane) -> bool #foreign box2d "b2IsValidPlane";

/// Is this a valid world position? Not NaN or infinity.
IsValidPosition :: (p: Pos) -> bool #foreign box2d "b2IsValidPosition";

/// Is this a valid world transform? Not NaN or infinity. Rotation is normalized.
IsValidWorldTransform :: (t: WorldTransform) -> bool #foreign box2d "b2IsValidWorldTransform";

/// @return the minimum of two integers
MinInt :: (a: s32, b: s32) -> s32 #foreign box2d "b2MinInt";

/// @return the maximum of two integers
MaxInt :: (a: s32, b: s32) -> s32 #foreign box2d "b2MaxInt";

/// @return the absolute value of an integer
AbsInt :: (a: s32) -> s32 #foreign box2d "b2AbsInt";

/// @return an integer clamped between a lower and upper bound
ClampInt :: (a: s32, lower: s32, upper: s32) -> s32 #foreign box2d "b2ClampInt";

/// https://en.wikipedia.org/wiki/Floor_and_ceiling_functions
CeilingInt :: (numerator: s32, denominator: s32) -> s32 #foreign box2d "b2CeilingInt";

/// @return the minimum of two floats
MinFloat :: (a: float, b: float) -> float #foreign box2d "b2MinFloat";

/// @return the maximum of two floats
MaxFloat :: (a: float, b: float) -> float #foreign box2d "b2MaxFloat";

/// @return the absolute value of a float
AbsFloat :: (a: float) -> float #foreign box2d "b2AbsFloat";

/// @return a float clamped between a lower and upper bound
ClampFloat :: (a: float, lower: float, upper: float) -> float #foreign box2d "b2ClampFloat";

/// Compute an approximate arctangent in the range [-pi, pi]
/// This is hand coded for cross-platform determinism. The atan2f
/// function in the standard library is not cross-platform deterministic.
///	Accurate to around 0.0023 degrees
Atan2 :: (y: float, x: float) -> float #foreign box2d "b2Atan2";

/// Compute the cosine and sine of an angle in radians. Implemented
/// for cross-platform determinism.
ComputeCosSin :: (radians: float) -> CosSin #foreign box2d "b2ComputeCosSin";

/// Vector dot product
Dot :: (a: Vec2, b: Vec2) -> float #foreign box2d "b2Dot";

/// Vector cross product. In 2D this yields a scalar.
Cross :: (a: Vec2, b: Vec2) -> float #foreign box2d "b2Cross";

/// Perform the cross product on a vector and a scalar. In 2D this produces a vector.
CrossVS :: (v: Vec2, s: float) -> Vec2 #foreign box2d "b2CrossVS";

/// Perform the cross product on a scalar and a vector. In 2D this produces a vector.
CrossSV :: (s: float, v: Vec2) -> Vec2 #foreign box2d "b2CrossSV";

/// Get a left pointing perpendicular vector. Equivalent to b2CrossSV(1.0f, v)
LeftPerp :: (v: Vec2) -> Vec2 #foreign box2d "b2LeftPerp";

/// Get a right pointing perpendicular vector. Equivalent to b2CrossVS(v, 1.0f)
RightPerp :: (v: Vec2) -> Vec2 #foreign box2d "b2RightPerp";

/// Vector addition
Add :: (a: Vec2, b: Vec2) -> Vec2 #foreign box2d "b2Add";

/// Vector subtraction
Sub :: (a: Vec2, b: Vec2) -> Vec2 #foreign box2d "b2Sub";

/// Vector negation
Neg :: (a: Vec2) -> Vec2 #foreign box2d "b2Neg";

/// Vector linear interpolation
/// https://fgiesen.wordpress.com/2012/08/15/linear-interpolation-past-present-and-future/
Lerp :: (a: Vec2, b: Vec2, t: float) -> Vec2 #foreign box2d "b2Lerp";

/// Component-wise multiplication
Mul :: (a: Vec2, b: Vec2) -> Vec2 #foreign box2d "b2Mul";

/// Multiply a scalar and vector
MulSV :: (s: float, v: Vec2) -> Vec2 #foreign box2d "b2MulSV";

/// a + s * b
MulAdd :: (a: Vec2, s: float, b: Vec2) -> Vec2 #foreign box2d "b2MulAdd";

/// a - s * b
MulSub :: (a: Vec2, s: float, b: Vec2) -> Vec2 #foreign box2d "b2MulSub";

/// Component-wise absolute vector
Abs :: (a: Vec2) -> Vec2 #foreign box2d "b2Abs";

/// Component-wise minimum vector
Min :: (a: Vec2, b: Vec2) -> Vec2 #foreign box2d "b2Min";

/// Component-wise maximum vector
Max :: (a: Vec2, b: Vec2) -> Vec2 #foreign box2d "b2Max";

/// Component-wise clamp vector v into the range [a, b]
Clamp :: (v: Vec2, a: Vec2, b: Vec2) -> Vec2 #foreign box2d "b2Clamp";

/// Get the length of this vector (the norm)
Length :: (v: Vec2) -> float #foreign box2d "b2Length";

/// Get the distance between two points
Distance :: (a: Vec2, b: Vec2) -> float #foreign box2d "b2Distance";

/// Convert a vector into a unit vector if possible, otherwise returns the zero vector.
/// todo MSVC is not inlining this function in several places per warning 4710
Normalize :: (a: Vec2) -> Vec2 #foreign box2d "b2Normalize";

/// Determines if the provided vector is normalized (norm(a) == 1).
IsNormalized :: (a: Vec2) -> bool #foreign box2d "b2IsNormalized";

/// Convert a vector into a unit vector if possible, otherwise returns the zero vector. Also
/// outputs the length.
GetLengthAndNormalize :: (length: *float, a: Vec2) -> Vec2 #foreign box2d "b2GetLengthAndNormalize";

/// Normalize rotation
NormalizeRot :: (q: Rot) -> Rot #foreign box2d "b2NormalizeRot";

/// Integrate rotation from angular velocity
/// @param q1 initial rotation
/// @param deltaAngle the angular displacement in radians
IntegrateRotation :: (q1: Rot, deltaAngle: float) -> Rot #foreign box2d "b2IntegrateRotation";

/// Get the length squared of this vector
LengthSquared :: (v: Vec2) -> float #foreign box2d "b2LengthSquared";

/// Get the distance squared between points
DistanceSquared :: (a: Vec2, b: Vec2) -> float #foreign box2d "b2DistanceSquared";

/// Make a rotation using an angle in radians
MakeRot :: (radians: float) -> Rot #foreign box2d "b2MakeRot";

/// Make a rotation using a unit vector
MakeRotFromUnitVector :: (unitVector: Vec2) -> Rot #foreign box2d "b2MakeRotFromUnitVector";

/// Compute the rotation between two unit vectors
ComputeRotationBetweenUnitVectors :: (v1: Vec2, v2: Vec2) -> Rot #foreign box2d "b2ComputeRotationBetweenUnitVectors";

/// Is this rotation normalized?
IsNormalizedRot :: (q: Rot) -> bool #foreign box2d "b2IsNormalizedRot";

/// Get the inverse of a rotation
InvertRot :: (a: Rot) -> Rot #foreign box2d "b2InvertRot";

/// Normalized linear interpolation
/// https://fgiesen.wordpress.com/2012/08/15/linear-interpolation-past-present-and-future/
///	https://web.archive.org/web/20170825184056/http://number-none.com/product/Understanding%20Slerp,%20Then%20Not%20Using%20It/
NLerp :: (q1: Rot, q2: Rot, t: float) -> Rot #foreign box2d "b2NLerp";

/// Compute the angular velocity necessary to rotate between two rotations over a give time
/// @param q1 initial rotation
/// @param q2 final rotation
/// @param inv_h inverse time step
ComputeAngularVelocity :: (q1: Rot, q2: Rot, inv_h: float) -> float #foreign box2d "b2ComputeAngularVelocity";

/// Get the angle in radians in the range [-pi, pi]
Rot_GetAngle :: (q: Rot) -> float #foreign box2d "b2Rot_GetAngle";

/// Get the x-axis
Rot_GetXAxis :: (q: Rot) -> Vec2 #foreign box2d "b2Rot_GetXAxis";

/// Get the y-axis
Rot_GetYAxis :: (q: Rot) -> Vec2 #foreign box2d "b2Rot_GetYAxis";

/// Multiply two rotations: q * r
MulRot :: (q: Rot, r: Rot) -> Rot #foreign box2d "b2MulRot";

/// Transpose multiply two rotations: inv(a) * b
/// This rotates a vector local in frame b into a vector local in frame a
InvMulRot :: (a: Rot, b: Rot) -> Rot #foreign box2d "b2InvMulRot";

/// Relative angle between a and b.
RelativeAngle :: (a: Rot, b: Rot) -> float #foreign box2d "b2RelativeAngle";

/// Convert any angle into the range [-pi, pi].
UnwindAngle :: (radians: float) -> float #foreign box2d "b2UnwindAngle";

/// Rotate a vector.
RotateVector :: (q: Rot, v: Vec2) -> Vec2 #foreign box2d "b2RotateVector";

/// Inverse rotate a vector.
InvRotateVector :: (q: Rot, v: Vec2) -> Vec2 #foreign box2d "b2InvRotateVector";

/// Transform a point (e.g. local space to world space).
TransformPoint :: (t: Transform, p: Vec2) -> Vec2 #foreign box2d "b2TransformPoint";

/// Inverse transform a point (e.g. world space to local space).
InvTransformPoint :: (t: Transform, p: Vec2) -> Vec2 #foreign box2d "b2InvTransformPoint";

/// Multiply two transforms. If the result is applied to a point p local to frame B,
/// the transform would first convert p to a point local to frame A, then into a point
/// in the world frame.
/// v2 = A.q.Rot(B.q.Rot(v1) + B.p) + A.p
///    = (A.q * B.q).Rot(v1) + A.q.Rot(B.p) + A.p
MulTransforms :: (A: Transform, B: Transform) -> Transform #foreign box2d "b2MulTransforms";

/// Creates a transform that converts a local point in frame B to a local point in frame A.
/// v2 = A.q' * (B.q * v1 + B.p - A.p)
///    = A.q' * B.q * v1 + A.q' * (B.p - A.p)
InvMulTransforms :: (A: Transform, B: Transform) -> Transform #foreign box2d "b2InvMulTransforms";

/// Convert a vector to a world position. no-op in single precision.
ToPos :: (v: Vec2) -> Pos #foreign box2d "b2ToPos";

/// Lossy conversion of a world position to a float vector. no-op in single precision.
ToVec2 :: (p: Pos) -> Vec2 #foreign box2d "b2ToVec2";

/// Narrow a world coordinate to float, rounding toward negative infinity. Use with
/// b2RoundUpFloat to build a conservative float box that always contains double bounds,
/// where plain rounding far from the origin could clip. nextafterf is an exact IEEE
/// operation, so this is cross-platform deterministic. With large world mode off this is
/// a plain conversion.
RoundDownFloat :: (x: float64) -> float #foreign box2d "b2RoundDownFloat";

/// Narrow a world coordinate to float, rounding toward positive infinity.
RoundUpFloat :: (x: float64) -> float #foreign box2d "b2RoundUpFloat";

/// a - b, demoted to float. The primary precision boundary operation.
SubPos :: (a: Pos, b: Pos) -> Vec2 #foreign box2d "b2SubPos";

/// p + d
OffsetPos :: (p: Pos, d: Vec2) -> Pos #foreign box2d "b2OffsetPos";

/// World position interpolation for sweeps and sampling.
LerpPosition :: (a: Pos, b: Pos, t: float) -> Pos #foreign box2d "b2LerpPosition";

/// Transform a local point to a world position. Rotation in float, translation in double.
TransformWorldPoint :: (t: WorldTransform, p: Vec2) -> Pos #foreign box2d "b2TransformWorldPoint";

/// Transform a world position to a local point. One double subtraction, then float.
InvTransformWorldPoint :: (t: WorldTransform, p: Pos) -> Vec2 #foreign box2d "b2InvTransformWorldPoint";

/// Relative transform of frame B in frame A.
InvMulWorldTransforms :: (A: WorldTransform, B: WorldTransform) -> Transform #foreign box2d "b2InvMulWorldTransforms";

/// Convert a local transform B into world space using world transform A.
MulWorldTransforms :: (A: WorldTransform, B: Transform) -> WorldTransform #foreign box2d "b2MulWorldTransforms";

/// Shift a world transform into the frame of a base position.
ToRelativeTransform :: (t: WorldTransform, base: Pos) -> Transform #foreign box2d "b2ToRelativeTransform";

/// Promote a float transform to a world transform. Lossless.
MakeWorldTransform :: (t: Transform) -> WorldTransform #foreign box2d "b2MakeWorldTransform";

/// Multiply a 2-by-2 matrix times a 2D vector
MulMV :: (A: Mat22, v: Vec2) -> Vec2 #foreign box2d "b2MulMV";

/// Get the inverse of a 2-by-2 matrix
GetInverse22 :: (A: Mat22) -> Mat22 #foreign box2d "b2GetInverse22";

/// Solve A * x = b, where b is a column vector. This is more efficient
/// than computing the inverse in one-shot cases.
Solve22 :: (A: Mat22, b: Vec2) -> Vec2 #foreign box2d "b2Solve22";

/// Does a fully contain b
AABB_Contains :: (a: AABB, b: AABB) -> bool #foreign box2d "b2AABB_Contains";

/// Get the center of the AABB.
AABB_Center :: (a: AABB) -> Vec2 #foreign box2d "b2AABB_Center";

/// Get the extents of the AABB (half-widths).
AABB_Extents :: (a: AABB) -> Vec2 #foreign box2d "b2AABB_Extents";

/// Union of two AABBs
AABB_Union :: (a: AABB, b: AABB) -> AABB #foreign box2d "b2AABB_Union";

/// Do a and b overlap
AABB_Overlaps :: (a: AABB, b: AABB) -> bool #foreign box2d "b2AABB_Overlaps";

/// Compute the bounding box of an array of circles
MakeAABB :: (points: *Vec2, count: s32, radius: float) -> AABB #foreign box2d "b2MakeAABB";

/// Signed separation of a point from a plane
PlaneSeparation :: (plane: Plane, point: Vec2) -> float #foreign box2d "b2PlaneSeparation";

/// One-dimensional mass-spring-damper simulation. Returns the new velocity given the position and time step.
/// You can then compute the new position using:
/// position += timeStep * newVelocity
/// This drives towards a zero position. By using implicit integration we get a stable solution
/// that doesn't require transcendental functions.
SpringDamper :: (hertz: float, dampingRatio: float, position: float, velocity: float, timeStep: float) -> float #foreign box2d "b2SpringDamper";

/// Box2D bases all length units on meters, but you may need different units for your game.
/// You can set this value to use different units. This should be done at application startup
/// and only modified once. Default value is 1.
/// For example, if your game uses pixels for units you can use pixels for all length values
/// sent to Box2D. There should be no extra cost. However, Box2D has some internal tolerances
/// and thresholds that have been tuned for meters. By calling this function, Box2D is able
/// to adjust those tolerances and thresholds to improve accuracy.
/// A good rule of thumb is to pass the height of your player character to this function. So
/// if your player character is 32 pixels high, then pass 32 to this function. Then you may
/// confidently use pixels for all the length values sent to Box2D. All length values returned
/// from Box2D will also be pixels because Box2D does not do any scaling internally.
/// However, you are now on the hook for coming up with good values for gravity, density, and
/// forces.
/// @warning This must be modified before any calls to Box2D
SetLengthUnitsPerMeter :: (lengthUnits: float) -> void #foreign box2d "b2SetLengthUnitsPerMeter";

/// Get the current length units per meter.
GetLengthUnitsPerMeter :: () -> float #foreign box2d "b2GetLengthUnitsPerMeter";

b2_lengthUnitsPerMeter: float #elsewhere box2d;

/// World id references a world instance. This should be treated as an opaque handle.
WorldId :: struct {
    index1:     u16;
    generation: u16;
}

/// Body id references a body instance. This should be treated as an opaque handle.
BodyId :: struct {
    index1:     s32;
    world0:     u16;
    generation: u16;
}

/// Shape id references a shape instance. This should be treated as an opaque handle.
ShapeId :: struct {
    index1:     s32;
    world0:     u16;
    generation: u16;
}

/// Chain id references a chain instances. This should be treated as an opaque handle.
ChainId :: struct {
    index1:     s32;
    world0:     u16;
    generation: u16;
}

/// Joint id references a joint instance. This should be treated as an opaque handle.
JointId :: struct {
    index1:     s32;
    world0:     u16;
    generation: u16;
}

/// Contact id references a contact instance. This should be treated as an opaque handled.
ContactId :: struct {
    index1:     s32;
    world0:     u16;
    padding:    s16;
    generation: u32;
}

/// Task interface
/// This is the prototype for a Box2D task. Your task system is expected to run this callback on a worker thread,
/// exactly once per enqueue, passing back the same taskContext pointer supplied to b2EnqueueTaskCallback.
/// @ingroup world
TaskCallback :: #type (taskContext: *void) -> void #c_call;

/// These functions can be provided to Box2D to invoke a task system.
/// Returns a pointer to the user's task object. May be nullptr. A nullptr indicates to Box2D that the work was executed
/// serially within the callback and there is no need to call b2FinishTaskCallback.
/// @ingroup world
EnqueueTaskCallback :: #type (task: TaskCallback, taskContext: *void, userContext: *void) -> *void #c_call;

/// Finishes a user task object that wraps a Box2D task.
/// @ingroup world
FinishTaskCallback :: #type (userTask: *void, userContext: *void) -> void #c_call;

/// Optional friction mixing callback. This intentionally provides no context objects because this is called
/// from a worker thread.
/// @warning This function should not attempt to modify Box2D state or user application state.
/// @ingroup world
FrictionCallback :: #type (frictionA: float, userMaterialIdA: u64, frictionB: float, userMaterialIdB: u64) -> float #c_call;

/// Optional restitution mixing callback. This intentionally provides no context objects because this is called
/// from a worker thread.
/// @warning This function should not attempt to modify Box2D state or user application state.
/// @ingroup world
RestitutionCallback :: #type (restitutionA: float, userMaterialIdA: u64, restitutionB: float, userMaterialIdB: u64) -> float #c_call;

/// Result from b2World_CastRayClosest
/// If there is initial overlap the fraction and normal will be zero while the point is an arbitrary point in the overlap region.
/// @ingroup world
RayResult :: struct {
    /// The shape hit.
    shapeId:    ShapeId;
    point:      Pos;
    normal:     Vec2;

    /// The fraction of the input ray.
    fraction:   float;

    /// The number of BVH nodes visited. Diagnostic.
    nodeVisits: s32;

    /// The number of BVH leaves visited. Diagnostic.
    leafVisits: s32;

    /// Did the ray hit? If false, all other data is invalid.
    hit:        bool;
}

/// Optional world capacities that can be used to avoid run-time allocations.
/// @see b2World_GetMaxCapacity
/// @ingroup world
Capacity :: struct {
    /// Number of expected static shapes.
    staticShapeCount:  s32;

    /// Number of expected dynamic and kinematic shapes.
    dynamicShapeCount: s32;

    /// Number of expected static bodies.
    staticBodyCount:   s32;

    /// Number of expected dynamic and kinematic bodies.
    dynamicBodyCount:  s32;

    /// Number of expected contacts.
    contactCount:      s32;
}

/// World definition used to create a simulation world.
/// Must be initialized using b2DefaultWorldDef().
/// @ingroup world
WorldDef :: struct {
    /// Gravity vector. Box2D has no up-vector defined.
    gravity:                      Vec2;

    /// Restitution speed threshold, usually in m/s. Collisions above this
    /// speed have restitution applied (will bounce).
    restitutionThreshold:         float;

    /// Number of iterations of the restitution solver. More iterations can lead to less box spinning.
    /// @see B2_MAX_RESTITUTION_ITERATIONS
    restitutionIterations:        s32;

    /// Enable full contact propagation in the restitution solver. Expensive.
    enableRestitutionPropagation: bool;

    /// Threshold speed for hit events. Usually meters per second.
    hitEventThreshold:            float;

    /// Contact stiffness. Cycles per second. Increasing this increases the speed of overlap recovery, but can introduce jitter.
    contactHertz:                 float;

    /// Contact bounciness. Non-dimensional. You can speed up overlap recovery by decreasing this with
    /// the trade-off that overlap resolution becomes more energetic.
    contactDampingRatio:          float;

    /// This parameter controls how fast overlap is resolved and usually has units of meters per second. This only
    /// puts a cap on the resolution speed. The resolution speed is increased by increasing the hertz and/or
    /// decreasing the damping ratio.
    contactSpeed:                 float;

    /// Maximum linear speed. Usually meters per second.
    maximumLinearSpeed:           float;

    /// Optional mixing callback for friction. The default uses sqrt(frictionA * frictionB).
    frictionCallback:             FrictionCallback;

    /// Optional mixing callback for restitution. The default uses max(restitutionA, restitutionB).
    restitutionCallback:          RestitutionCallback;

    /// Can bodies go to sleep to improve performance
    enableSleep:                  bool;

    /// Enable continuous collision
    enableContinuous:             bool;

    /// Number of workers for multithreading. Box2D performs best when using performance cores and
    /// accessing a single L3 cache (uniform memory). Efficiency cores and SMT provide
    /// little benefit and may even harm performance.
    /// This is clamped to the range [1, B2_MAX_WORKERS].
    /// Using a value above 1 will turn on multithreading. If task callbacks are provided
    /// then Box2D will use the user provided task system. Otherwise Box2D will create threads and use
    /// an internal scheduler.
    workerCount:                  s32;

    /// Function to spawn tasks
    enqueueTask:                  EnqueueTaskCallback;

    /// Function to finish a task
    finishTask:                   FinishTaskCallback;

    /// User context that is provided to enqueueTask and finishTask
    userTaskContext:              *void;

    /// User data
    userData:                     *void;

    /// Optional initial capacities
    capacity:                     Capacity;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:                s32;
}

/// Use this to initialize your world definition
/// @ingroup world
DefaultWorldDef :: () -> WorldDef #foreign box2d "b2DefaultWorldDef";

/// The body simulation type.
/// Each body is one of these three types. The type determines how the body behaves in the simulation.
/// @ingroup body
BodyType :: enum s32 {
    staticBody    :: 0;

    kinematicBody :: 1;

    dynamicBody   :: 2;

    bodyTypeCount :: 3;

    b2_staticBody    :: staticBody;

    b2_kinematicBody :: kinematicBody;

    b2_dynamicBody   :: dynamicBody;

    b2_bodyTypeCount :: bodyTypeCount;
}

/// Motion locks to restrict the body movement
MotionLocks :: struct {
    /// Prevent translation along the x-axis
    linearX:  bool;

    /// Prevent translation along the y-axis
    linearY:  bool;

    /// Prevent rotation around the z-axis
    angularZ: bool;
}

/// A body definition holds all the data needed to construct a rigid body.
/// You can safely re-use body definitions. Shapes are added to a body after construction.
/// Body definitions are temporary objects used to bundle creation parameters.
/// Must be initialized using b2DefaultBodyDef().
/// @ingroup body
BodyDef :: struct {
    /// The body type: static, kinematic, or dynamic.
    type:                   BodyType;

    /// The initial world position of the body. Bodies should be created with the desired position.
    /// @note Creating bodies at the origin and then moving them nearly doubles the cost of body creation, especially
    /// if the body is moved after shapes have been added.
    position:               Pos;

    /// The initial world rotation of the body. Use b2MakeRot() if you have an angle.
    rotation:               Rot;

    /// The initial linear velocity of the body's origin. Usually in meters per second.
    linearVelocity:         Vec2;

    /// The initial angular velocity of the body. Radians per second.
    angularVelocity:        float;

    /// Linear damping is used to reduce the linear velocity. The damping parameter
    /// can be larger than 1 but the damping effect becomes sensitive to the
    /// time step when the damping parameter is large.
    /// Generally linear damping is undesirable because it makes objects move slowly
    /// as if they are floating.
    linearDamping:          float;

    /// Angular damping is used to reduce the angular velocity. The damping parameter
    /// can be larger than 1.0f but the damping effect becomes sensitive to the
    /// time step when the damping parameter is large.
    /// Angular damping can be use slow down rotating bodies.
    angularDamping:         float;

    /// Scale the gravity applied to this body. Non-dimensional.
    gravityScale:           float;

    /// Sleep speed threshold, default is 0.05 meters per second
    sleepThreshold:         float;

    /// Continuous collision safety factor. The solver only uses continuous collision if there is a
    /// risk of tunneling. If the body is moving fast enough to risk tunneling then it is considered a "fast body".
    /// This improves performance and prevents movement hitches. If a body moving N meter risks tunneling, then the
    /// body will be considered fast if it moves more than a safetyFactor times N meters over one full time step.
    /// Non-dimensional. Recommended range [0.01, 0.5]. Default is 0.5 for high performance with low tunneling risk.
    safetyFactor:           float;

    /// Optional body name for debugging. Up to B2_NAME_LENGTH characters
    name:                   *u8;

    /// Use this to store application specific body data.
    userData:               *void;

    /// Motions locks to restrict linear and angular movement.
    /// Caution: may lead to softer constraints along the locked direction
    motionLocks:            MotionLocks;

    /// Set this flag to false if this body should never fall asleep.
    enableSleep:            bool;

    /// Is this body initially awake or sleeping?
    isAwake:                bool;

    /// Treat this body as a high speed object that performs continuous collision detection
    /// against dynamic and kinematic bodies, but not other bullet bodies.
    /// @warning Bullets should be used sparingly. They are not a solution for general dynamic-versus-dynamic
    /// continuous collision. They do not guarantee accurate collision if both bodies are fast moving because
    /// the bullet does a continuous check after all non-bullet bodies have moved. You could get unlucky and have
    /// the bullet body end a time step very close to a non-bullet body and the non-bullet body then moves over
    /// the bullet body. In continuous collision, initial overlap is ignored to avoid freezing bodies in place.
    /// I do not recommend using them for game projectiles if precise collision timing is needed. Instead consider
    /// using a ray or shape cast. You can use a marching ray or shape cast for projectile that moves over time.
    /// If you want a fast moving projectile to collide with a fast moving target, you need to consider the relative
    /// movement in your ray or shape cast. This is out of the scope of Box2D.
    /// So what are good use cases for bullets? Pinball games or games with dynamic containers that hold other objects.
    /// It should be a use case where it doesn't break the game if there is a collision missed, but having them
    /// captured improves the quality of the game.
    isBullet:               bool;

    /// Used to disable a body. A disabled body does not move or collide.
    isEnabled:              bool;

    /// This allows this body to bypass rotational speed limits. Should only be used
    /// for circular objects, like wheels.
    allowFastRotation:      bool;

    /// Enable contact recycling. True by default. Leaving this enabled improves performance
    /// but may lead to ghost collision that should be avoided on characters.
    enableContactRecycling: bool;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:          s32;
}

/// Use this to initialize your body definition
/// @ingroup body
DefaultBodyDef :: () -> BodyDef #foreign box2d "b2DefaultBodyDef";

/// This is used to filter collision on shapes. It affects shape-vs-shape collision
/// and shape-versus-query collision (such as b2World_CastRay).
/// @ingroup shape
Filter :: struct {
    /// The collision category bits. Normally you would just set one bit. The category bits should
    /// represent your application object types. For example:
    /// @code{.cpp}
    /// enum MyCategories
    /// {
    ///    Static  = 0x00000001,
    ///    Dynamic = 0x00000002,
    ///    Debris  = 0x00000004,
    ///    Player  = 0x00000008,
    ///    // etc
    /// };
    /// @endcode
    categoryBits: u64;

    /// The collision mask bits. This states the categories that this
    /// shape would accept for collision.
    /// For example, you may want your player to only collide with static objects
    /// and other players.
    /// @code{.c}
    /// maskBits = Static | Player;
    /// @endcode
    maskBits:     u64;

    /// Collision groups allow a certain group of objects to never collide (negative)
    /// or always collide (positive). A group index of zero has no effect. Non-zero group filtering
    /// always wins against the mask bits.
    /// For example, you may want ragdolls to collide with other ragdolls but you don't want
    /// ragdoll self-collision. In this case you would give each ragdoll a unique negative group index
    /// and apply that group index to all shapes on the ragdoll.
    groupIndex:   s32;
}

/// Use this to initialize your filter
/// @ingroup shape
DefaultFilter :: () -> Filter #foreign box2d "b2DefaultFilter";

/// The query filter is used to filter collisions between queries and shapes. For example,
/// you may want a ray-cast representing a projectile to hit players and the static environment
/// but not debris.
/// @ingroup shape
QueryFilter :: struct {
    /// The collision category bits of this query. Normally you would just set one bit.
    categoryBits: u64;

    /// The collision mask bits. This states the shape categories that this
    /// query would accept for collision.
    maskBits:     u64;
}

/// Use this to initialize your query filter
/// @ingroup shape
DefaultQueryFilter :: () -> QueryFilter #foreign box2d "b2DefaultQueryFilter";

/// Shape type
/// @ingroup shape
ShapeType :: enum s32 {
    circleShape       :: 0;

    capsuleShape      :: 1;

    segmentShape      :: 2;

    polygonShape      :: 3;

    chainSegmentShape :: 4;

    shapeTypeCount    :: 5;

    b2_circleShape       :: circleShape;

    b2_capsuleShape      :: capsuleShape;

    b2_segmentShape      :: segmentShape;

    b2_polygonShape      :: polygonShape;

    b2_chainSegmentShape :: chainSegmentShape;

    b2_shapeTypeCount    :: shapeTypeCount;
}

/// Surface materials allow chain shapes to have per segment surface properties.
/// @ingroup shape
SurfaceMaterial :: struct {
    /// The Coulomb (dry) friction coefficient, usually in the range [0,1].
    friction:          float;

    /// The coefficient of restitution (bounce) usually in the range [0,1].
    /// https://en.wikipedia.org/wiki/Coefficient_of_restitution
    restitution:       float;

    /// The rolling resistance usually in the range [0,1].
    rollingResistance: float;

    /// The tangent speed for conveyor belts
    tangentSpeed:      float;

    /// User material identifier. This is passed with query results and to friction and restitution
    /// combining functions. It is not used internally.
    userMaterialId:    u64;

    /// Custom debug draw color.
    customColor:       u32;
}

/// Use this to initialize your surface material
/// @ingroup shape
DefaultSurfaceMaterial :: () -> SurfaceMaterial #foreign box2d "b2DefaultSurfaceMaterial";

/// Used to create a shape.
/// This is a temporary object used to bundle shape creation parameters. You may use
/// the same shape definition to create multiple shapes.
/// Must be initialized using b2DefaultShapeDef().
/// @ingroup shape
ShapeDef :: struct {
    /// Use this to store application specific shape data.
    userData:              *void;

    /// The surface material for this shape.
    material:              SurfaceMaterial;

    /// The density, usually in kg/m^2.
    /// This is not part of the surface material because this is for the interior, which may have
    /// other considerations, such as being hollow. For example a wood barrel may be hollow or full of water.
    density:               float;

    /// Collision filtering data.
    filter:                Filter;

    /// Enable custom filtering. Only one of the two shapes needs to enable custom filtering. See b2WorldDef.
    enableCustomFiltering: bool;

    /// A sensor shape generates overlap events but never generates a collision response.
    /// Sensors do not have continuous collision. Instead, use a ray or shape cast for those scenarios.
    /// Sensors still contribute to the body mass if they have non-zero density.
    /// @note Sensor events are disabled by default.
    /// @see enableSensorEvents
    isSensor:              bool;

    /// Enable sensor events for this shape. This applies to sensors and non-sensors. Both shapes involved must have this flag set
    /// to true. False by default, even for sensors.
    enableSensorEvents:    bool;

    /// Enable contact events for this shape. Only applies to kinematic and dynamic bodies. Only one shape involved needs this
    /// flag set to true. Ignored for sensors. False by default.
    enableContactEvents:   bool;

    /// Enable hit events for this shape. Only applies to kinematic and dynamic bodies. Only one shape involved needs this flag
    /// set to true. Ignored for sensors. False by default.
    enableHitEvents:       bool;

    /// Enable pre-solve contact events for this shape. Only applies to dynamic bodies. These are expensive
    /// and must be carefully handled due to multithreading. Ignored for sensors.
    enablePreSolveEvents:  bool;

    /// When shapes are created they will scan the environment for collision the next time step. This can significantly slow down
    /// static body creation when there are many static shapes.
    /// This is flag is ignored for dynamic and kinematic shapes which always invoke contact creation.
    invokeContactCreation: bool;

    /// Should the body update the mass properties when this shape is created. Default is true.
    /// Warning: if this is false, you MUST call b2Body_UpdateMassFromShapes or b2Body_SetMassData before simulating the world.
    updateBodyMass:        bool;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:         s32;
}

/// Use this to initialize your shape definition
/// @ingroup shape
DefaultShapeDef :: () -> ShapeDef #foreign box2d "b2DefaultShapeDef";

/// Used to create a chain of line segments. This is designed to eliminate ghost collisions with some limitations.
/// - chains are one-sided
/// - chains have no mass and should be used on static bodies
/// - chains have a counter-clockwise winding order (normal points right of segment direction)
/// - chains are either a loop or open
/// - the distance between any two points must be greater than B2_LINEAR_SLOP
/// - a chain shape should not self intersect (this is not validated)
/// - an open chain shape needs a leading and trailing ghost point.
/// - you may overlap two open chains using the ghost points to get smooth collision.
/// - a chain shape creates multiple line segment shapes on the body
/// https://en.wikipedia.org/wiki/Polygonal_chain
/// Must be initialized using b2DefaultChainDef().
/// @warning Do not use chain shapes unless you understand the limitations. This is an advanced feature.
/// @ingroup shape
ChainDef :: struct {
    /// Use this to store application specific shape data.
    userData:           *void;

    /// Array of chain points. Each consecutive pair forms a segment. For a loop
    /// the last and first point form a segment. Cloned.
    points:             *Vec2;

    /// The point count. At least 2 for an open chain and at least 3 for a loop.
    /// segmentCount = isLoop ? pointCount : pointCount - 1
    pointCount:         s32;

    /// Leading ghost point for an open chain. Distance from first point must be greater
    /// than B2_LINEAR_SLOP. Ignored for loops.
    ghost1:             Vec2;

    /// Ending ghost point for an open chain. Distance from last point must be greater
    /// than B2_LINEAR_SLOP. Ignored for loops.
    ghost2:             Vec2;

    /// One material for the whole chain or one for each segment. Cloned.
    materials:          *SurfaceMaterial;

    /// The material count. Must be 1 or the segment count.
    materialCount:      s32;

    /// Contact filtering data.
    filter:             Filter;

    /// Indicates a closed chain formed by connecting the first and last point.
    isLoop:             bool;

    /// Enable sensors to detect this chain. False by default.
    enableSensorEvents: bool;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:      s32;
}

/// Use this to initialize your chain definition
/// @ingroup shape
DefaultChainDef :: () -> ChainDef #foreign box2d "b2DefaultChainDef";

/// Profiling data. Times are in milliseconds.
/// Comments below are just to make Doxygen happy.
Profile :: struct {
    step:                float; ///< profile
    pairs:               float; ///< profile
    collide:             float; ///< profile
    solve:               float; ///< profile
    solverSetup:         float; ///< profile
    constraints:         float; ///< profile
    prepareConstraints:  float; ///< profile
    integrateVelocities: float; ///< profile
    warmStart:           float; ///< profile
    solveImpulses:       float; ///< profile
    integratePositions:  float; ///< profile
    relaxImpulses:       float; ///< profile
    restitution:         float; ///< profile
    storeImpulses:       float; ///< profile
    splitIslands:        float; ///< profile
    transforms:          float; ///< profile
    sensorHits:          float; ///< profile
    jointEvents:         float; ///< profile
    hitEvents:           float; ///< profile
    refit:               float; ///< profile
    bullets:             float; ///< profile
    sleepIslands:        float; ///< profile
    sensors:             float; ///< profile
}

/// Counters that give details of the simulation size.
/// Comments below are just to make Doxygen happy.
Counters :: struct {
    byteCount:            s64; ///< counter
    bodyCount:            s32; ///< counter
    shapeCount:           s32; ///< counter
    contactCount:         s32; ///< counter
    jointCount:           s32; ///< counter
    islandCount:          s32; ///< counter
    stackUsed:            s32; ///< counter
    staticTreeHeight:     s32; ///< counter
    treeHeight:           s32; ///< counter
    taskCount:            s32; ///< counter
    colorCounts:          [24] s32; ///< counter

    /// Number of contacts touched by the collide pass (graph contacts + awake-set non-touching).
    awakeContactCount:    s32;

    /// Number of contacts recycled in the most recent step.
    recycledContactCount: s32;
}

/// Joint type enumeration
///
/// This is useful because all joint types use b2JointId and sometimes you
/// want to get the type of a joint.
/// @ingroup joint
JointType :: enum s32 {
    distanceJoint  :: 0;
    filterJoint    :: 1;
    motorJoint     :: 2;
    moverJoint     :: 3;
    pogoJoint      :: 4;
    prismaticJoint :: 5;
    revoluteJoint  :: 6;
    weldJoint      :: 7;
    wheelJoint     :: 8;

    b2_distanceJoint  :: distanceJoint;
    b2_filterJoint    :: filterJoint;
    b2_motorJoint     :: motorJoint;
    b2_moverJoint     :: moverJoint;
    b2_pogoJoint      :: pogoJoint;
    b2_prismaticJoint :: prismaticJoint;
    b2_revoluteJoint  :: revoluteJoint;
    b2_weldJoint      :: weldJoint;
    b2_wheelJoint     :: wheelJoint;
}

/// Base joint definition used by all joint types.
/// The local frames are measured from the body's origin rather than the center of mass because:
/// 1. you might not know where the center of mass will be
/// 2. if you add/remove shapes from a body and recompute the mass, the joints will be broken
JointDef :: struct {
    /// User data pointer
    userData:               *void;

    /// The first attached body
    bodyIdA:                BodyId;

    /// The second attached body
    bodyIdB:                BodyId;

    /// The first local joint frame
    localFrameA:            Transform;

    /// The second local joint frame
    localFrameB:            Transform;

    /// Force threshold for joint events
    forceThreshold:         float;

    /// Torque threshold for joint events
    torqueThreshold:        float;

    /// Constraint hertz (advanced feature)
    constraintHertz:        float;

    /// Constraint damping ratio (advanced feature)
    constraintDampingRatio: float;

    /// Debug draw scale
    drawScale:              float;

    /// Set this flag to true if the attached bodies should collide
    collideConnected:       bool;
}

/// Distance joint definition
/// Connects a point on body A with a point on body B by a segment.
/// Useful for ropes and springs.
/// @ingroup distance_joint
DistanceJointDef :: struct {
    /// Base joint definition
    base:             JointDef;

    /// The rest length of this joint. Clamped to a stable minimum value.
    length:           float;

    /// Enable the distance constraint to behave like a spring. If false
    /// then the distance joint will be rigid, overriding the limit and motor.
    enableSpring:     bool;

    /// The lower spring force controls how much tension it can sustain
    lowerSpringForce: float;

    /// The upper spring force controls how much compression it an sustain
    upperSpringForce: float;

    /// The spring linear stiffness Hertz, cycles per second
    hertz:            float;

    /// The spring linear damping ratio, non-dimensional
    dampingRatio:     float;

    /// Enable/disable the joint limit
    enableLimit:      bool;

    /// Minimum length for limit. Clamped to a stable minimum value.
    minLength:        float;

    /// Maximum length for limit. Must be greater than or equal to the minimum length.
    maxLength:        float;

    /// Enable/disable the joint motor
    enableMotor:      bool;

    /// The maximum motor force, usually in newtons
    maxMotorForce:    float;

    /// The desired motor speed, usually in meters per second
    motorSpeed:       float;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:    s32;
}

/// Use this to initialize your joint definition
/// @ingroup distance_joint
DefaultDistanceJointDef :: () -> DistanceJointDef #foreign box2d "b2DefaultDistanceJointDef";

/// A filter joint is used to disable collision between two specific bodies.
///
/// @ingroup filter_joint
FilterJointDef :: struct {
    /// Base joint definition
    base:          JointDef;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue: s32;
}

/// Use this to initialize your joint definition
/// @ingroup filter_joint
DefaultFilterJointDef :: () -> FilterJointDef #foreign box2d "b2DefaultFilterJointDef";

/// A motor joint is used to control the relative velocity and or transform between two bodies.
/// With a velocity of zero this acts like top-down friction.
/// @ingroup motor_joint
MotorJointDef :: struct {
    /// Base joint definition
    base:                JointDef;

    /// The desired linear velocity
    linearVelocity:      Vec2;

    /// The maximum motor force in newtons
    maxVelocityForce:    float;

    /// The desired angular velocity
    angularVelocity:     float;

    /// The maximum motor torque in newton-meters
    maxVelocityTorque:   float;

    /// Linear spring hertz for position control
    linearHertz:         float;

    /// Linear spring damping ratio
    linearDampingRatio:  float;

    /// Maximum spring force in newtons
    maxSpringForce:      float;

    /// Angular spring hertz for position control
    angularHertz:        float;

    /// Angular spring damping ratio
    angularDampingRatio: float;

    /// Maximum spring torque in newton-meters
    maxSpringTorque:     float;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:       s32;
}

/// Use this to initialize your joint definition
/// @ingroup motor_joint
DefaultMotorJointDef :: () -> MotorJointDef #foreign box2d "b2DefaultMotorJointDef";

/// A mover joint is used to move a dynamic character mover through velocity commands.
/// The x and y directions are handled separately. Does not affect rotation.
/// @ingroup mover_joint
MoverJointDef :: struct {
    /// Base joint definition
    base:             JointDef;

    /// The desired linear velocity
    linearVelocity:   Vec2;

    /// The maximum motor force in newtons.
    maxVelocityForce: Vec2;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:    s32;
}

/// Use this to initialize your joint definition
/// @ingroup mover_joint
DefaultMoverJointDef :: () -> MoverJointDef #foreign box2d "b2DefaultMoverJointDef";

/// Pogo joint definition
/// @ingroup pogo_joint
PogoJointDef :: struct {
    /// Base joint definition
    base:                JointDef;

    /// Normal vector at the contact
    normal:              Vec2;

    /// The spring stiffness Hertz, cycles per second
    hertz:               float;

    /// The spring damping ratio, non-dimensional
    dampingRatio:        float;

    /// Spring length.
    restLength:          float;

    /// Maximum tension force. Controls how sticky the mover is to ground.
    maxTensionForce:     float;

    /// Maximum compression force. How hard the pogo pushes the mover up from the ground.
    maxCompressionForce: float;

    /// The initial pogo internal impulse. The pogo is typically recreated every frame. This
    /// gives a way to move the internal state forward for smoother spring behavior.
    impulse:             float;

    /// The initial pogo internal velocity. The pogo is typically recreated every frame. This
    /// gives a way to move the internal state forward for smoother spring behavior.
    velocity:            float;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:       s32;
}

/// Use this to initialize your joint definition
/// @ingroup pogo_joint
DefaultPogoJointDef :: () -> PogoJointDef #foreign box2d "b2DefaultPogoJointDef";

/// Prismatic joint definition
/// Body B may slide along the x-axis in local frame A. Body B cannot rotate relative to body A.
/// The joint translation is zero when the local frame origins coincide in world space.
/// @ingroup prismatic_joint
PrismaticJointDef :: struct {
    /// Base joint definition
    base:              JointDef;

    /// Enable a linear spring along the prismatic joint axis
    enableSpring:      bool;

    /// The spring stiffness Hertz, cycles per second
    hertz:             float;

    /// The spring damping ratio, non-dimensional
    dampingRatio:      float;

    /// The target translation for the joint in meters. The spring-damper will drive
    /// to this translation.
    targetTranslation: float;

    /// Enable/disable the joint limit
    enableLimit:       bool;

    /// The lower translation limit
    lowerTranslation:  float;

    /// The upper translation limit
    upperTranslation:  float;

    /// Enable/disable the joint motor
    enableMotor:       bool;

    /// The maximum motor force, typically in newtons
    maxMotorForce:     float;

    /// The desired motor speed, typically in meters per second
    motorSpeed:        float;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:     s32;
}

/// Use this to initialize your joint definition
/// @ingroup prismatic_joint
DefaultPrismaticJointDef :: () -> PrismaticJointDef #foreign box2d "b2DefaultPrismaticJointDef";

/// Revolute joint definition
/// A point on body B is fixed to a point on body A. Allows relative rotation.
/// @ingroup revolute_joint
RevoluteJointDef :: struct {
    /// Base joint definition
    base:           JointDef;

    /// The target angle for the joint in radians. The spring-damper will drive
    /// to this angle.
    targetAngle:    float;

    /// Enable a rotational spring on the revolute hinge axis
    enableSpring:   bool;

    /// The spring stiffness Hertz, cycles per second
    hertz:          float;

    /// The spring damping ratio, non-dimensional
    dampingRatio:   float;

    /// A flag to enable joint limits
    enableLimit:    bool;

    /// The lower angle for the joint limit in radians. Minimum of -0.99*pi radians.
    lowerAngle:     float;

    /// The upper angle for the joint limit in radians. Maximum of 0.99*pi radians.
    upperAngle:     float;

    /// A flag to enable the joint motor
    enableMotor:    bool;

    /// The maximum motor torque, typically in newton-meters
    maxMotorTorque: float;

    /// The desired motor speed in radians per second
    motorSpeed:     float;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:  s32;
}

/// Use this to initialize your joint definition.
/// @ingroup revolute_joint
DefaultRevoluteJointDef :: () -> RevoluteJointDef #foreign box2d "b2DefaultRevoluteJointDef";

/// Weld joint definition
/// Connects two bodies together rigidly. This constraint provides springs to mimic
/// soft-body simulation.
/// @note The approximate solver in Box2D cannot hold many bodies together rigidly
/// @ingroup weld_joint
WeldJointDef :: struct {
    /// Base joint definition
    base:                JointDef;

    /// Linear stiffness expressed as Hertz (cycles per second). Use zero for maximum stiffness.
    linearHertz:         float;

    /// Angular stiffness as Hertz (cycles per second). Use zero for maximum stiffness.
    angularHertz:        float;

    /// Linear damping ratio, non-dimensional. Use 1 for critical damping.
    linearDampingRatio:  float;

    /// Linear damping ratio, non-dimensional. Use 1 for critical damping.
    angularDampingRatio: float;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:       s32;
}

/// Use this to initialize your joint definition
/// @ingroup weld_joint
DefaultWeldJointDef :: () -> WeldJointDef #foreign box2d "b2DefaultWeldJointDef";

/// Wheel joint definition
/// Body B is a wheel that may rotate freely and slide along the local x-axis in frame A.
/// The joint translation is zero when the local frame origins coincide in world space.
/// @ingroup wheel_joint
WheelJointDef :: struct {
    /// Base joint definition
    base:             JointDef;

    /// Enable a linear spring along the local axis
    enableSpring:     bool;

    /// Spring stiffness in Hertz
    hertz:            float;

    /// Spring damping ratio, non-dimensional
    dampingRatio:     float;

    /// Enable/disable the joint linear limit
    enableLimit:      bool;

    /// The lower translation limit
    lowerTranslation: float;

    /// The upper translation limit
    upperTranslation: float;

    /// Enable/disable the joint rotational motor
    enableMotor:      bool;

    /// The maximum motor torque, typically in newton-meters
    maxMotorTorque:   float;

    /// The desired motor speed in radians per second
    motorSpeed:       float;

    /// Used internally to detect a valid definition. DO NOT SET.
    internalValue:    s32;
}

/// Use this to initialize your joint definition
/// @ingroup wheel_joint
DefaultWheelJointDef :: () -> WheelJointDef #foreign box2d "b2DefaultWheelJointDef";

/// The explosion definition is used to configure options for explosions. Explosions
/// consider shape geometry when computing the impulse.
/// @ingroup world
ExplosionDef :: struct {
    /// Mask bits to filter shapes
    maskBits:         u64;

    /// The center of the explosion in world space
    position:         Pos;

    /// The radius of the explosion
    radius:           float;

    /// The falloff distance beyond the radius. Impulse is reduced to zero at this distance.
    falloff:          float;

    /// Impulse per unit length. This applies an impulse according to the shape perimeter that
    /// is facing the explosion. Explosions only apply to circles, capsules, and polygons. This
    /// may be negative for implosions.
    impulsePerLength: float;
}

/// Use this to initialize your explosion definition
/// @ingroup world
DefaultExplosionDef :: () -> ExplosionDef #foreign box2d "b2DefaultExplosionDef";

/// A begin touch event is generated when a shape starts to overlap a sensor shape.
SensorBeginTouchEvent :: struct {
    /// The id of the sensor shape
    sensorShapeId:  ShapeId;

    /// The id of the shape that began touching the sensor shape
    visitorShapeId: ShapeId;
}

/// An end touch event is generated when a shape stops overlapping a sensor shape.
///	These include things like setting the transform, destroying a body or shape, or changing
///	a filter. You will also get an end event if the sensor or visitor are destroyed.
///	Therefore you should always confirm the shape id is valid using b2Shape_IsValid.
SensorEndTouchEvent :: struct {
    /// The id of the sensor shape
    ///	@warning this shape may have been destroyed
    ///	@see b2Shape_IsValid
    sensorShapeId:  ShapeId;

    /// The id of the shape that stopped touching the sensor shape
    ///	@warning this shape may have been destroyed
    ///	@see b2Shape_IsValid
    visitorShapeId: ShapeId;
}

/// Sensor events are buffered in the world and are available
/// as begin/end overlap event arrays after the time step is complete.
/// Note: these may become invalid if bodies and/or shapes are destroyed
SensorEvents :: struct {
    /// Array of sensor begin touch events
    beginEvents: *SensorBeginTouchEvent;

    /// Array of sensor end touch events
    endEvents:   *SensorEndTouchEvent;

    /// The number of begin touch events
    beginCount:  s32;

    /// The number of end touch events
    endCount:    s32;
}

/// A begin touch event is generated when two shapes begin touching.
ContactBeginTouchEvent :: struct {
    /// Id of the first shape
    shapeIdA:  ShapeId;

    /// Id of the second shape
    shapeIdB:  ShapeId;

    /// The transient contact id. This contact maybe destroyed automatically when the world is modified or simulated.
    /// Used b2Contact_IsValid before using this id.
    contactId: ContactId;
}

/// An end touch event is generated when two shapes stop touching.
///	You will get an end event if you do anything that destroys contacts previous to the last
///	world step. These include things like setting the transform, destroying a body
///	or shape, or changing a filter or body type.
ContactEndTouchEvent :: struct {
    /// Id of the first shape
    ///	@warning this shape may have been destroyed
    ///	@see b2Shape_IsValid
    shapeIdA:  ShapeId;

    /// Id of the second shape
    ///	@warning this shape may have been destroyed
    ///	@see b2Shape_IsValid
    shapeIdB:  ShapeId;

    /// Id of the contact.
    ///	@warning this contact may have been destroyed
    ///	@see b2Contact_IsValid
    contactId: ContactId;
}

/// A hit touch event is generated when two shapes collide with a speed faster than the hit speed threshold.
/// This may be reported for speculative contacts that have a confirmed impulse.
ContactHitEvent :: struct {
    /// Id of the first shape
    shapeIdA:      ShapeId;

    /// Id of the second shape
    shapeIdB:      ShapeId;

    /// Id of the contact.
    ///	@warning this contact may have been destroyed
    ///	@see b2Contact_IsValid
    contactId:     ContactId;

    /// Point where the shapes hit. This is a mid-point between the two surfaces. It could be
    /// a speculative point where the shapes were not touching at the beginning of the time
    /// step. The point is reconstructed after the step, so when both bodies are moving it may
    /// trail the impact by up to one step of motion.
    point:         Pos;

    /// Normal vector pointing from shape A to shape B
    normal:        Vec2;

    /// The speed the shapes are approaching. Always positive. Typically in meters per second.
    approachSpeed: float;
}

/// Contact events are buffered in the Box2D world and are available
/// as event arrays after the time step is complete.
/// Note: these may become invalid if bodies and/or shapes are destroyed
ContactEvents :: struct {
    /// Array of begin touch events
    beginEvents: *ContactBeginTouchEvent;

    /// Array of end touch events
    endEvents:   *ContactEndTouchEvent;

    /// Array of hit events
    hitEvents:   *ContactHitEvent;

    /// Number of begin touch events
    beginCount:  s32;

    /// Number of end touch events
    endCount:    s32;

    /// Number of hit events
    hitCount:    s32;
}

/// Body move events triggered when a body moves.
/// Triggered when a body moves due to simulation. Not reported for bodies moved by the user.
/// This also has a flag to indicate that the body went to sleep so the application can also
/// sleep that actor/entity/object associated with the body.
/// On the other hand if the flag does not indicate the body went to sleep then the application
/// can treat the actor/entity/object associated with the body as awake.
/// This is an efficient way for an application to update game object transforms rather than
/// calling functions such as b2Body_GetTransform() because this data is delivered as a contiguous array
/// and it is only populated with bodies that have moved.
/// @note If sleeping is disabled all dynamic and kinematic bodies will trigger move events.
BodyMoveEvent :: struct {
    /// The body user data.
    userData:   *void;
    transform:  WorldTransform;
    bodyId:     BodyId;

    /// Did the body fall asleep this time step?
    fellAsleep: bool;
}

/// Body events are buffered in the Box2D world and are available
/// as event arrays after the time step is complete.
/// Note: this data becomes invalid if bodies are destroyed
BodyEvents :: struct {
    /// Array of move events
    moveEvents: *BodyMoveEvent;

    /// Number of move events
    moveCount:  s32;
}

/// Joint events report joints that are awake and have a force and/or torque exceeding the threshold
/// The observed forces and torques are not returned for efficiency reasons.
JointEvent :: struct {
    /// The joint id
    jointId:  JointId;

    /// The user data from the joint for convenience
    userData: *void;
}

/// Joint events are buffered in the world and are available
/// as event arrays after the time step is complete.
/// Note: this data becomes invalid if joints are destroyed
JointEvents :: struct {
    /// Array of events
    jointEvents: *JointEvent;

    /// Number of events
    count:       s32;
}

/// The contact data for two shapes. By convention the manifold normal points
/// from shape A to shape B.
/// @see b2Shape_GetContactData() and b2Body_GetContactData()
ContactData :: struct {
    /// The contact id. You may hold onto this to track a contact across time steps.
    /// This id may become orphaned. Use b2Contact_IsValid before using it for other functions.
    contactId: ContactId;

    /// The first shape id.
    shapeIdA:  ShapeId;

    /// The second shape id.
    shapeIdB:  ShapeId;

    /// The manifold copied from the contact.
    manifold:  Manifold;
}

/// Prototype for a contact filter callback.
/// This is called when a contact pair is considered for collision. This allows you to
/// perform custom logic to prevent collision between shapes. This is only called if
/// one of the two shapes has custom filtering enabled.
/// Notes:
/// - this function must be thread-safe
/// - this is only called if one of the two shapes has enabled custom filtering
/// - this may be called for awake dynamic bodies and sensors
/// Return false if you want to disable the collision
/// @see b2ShapeDef
/// @warning Do not attempt to modify the world inside this callback
/// @ingroup world
CustomFilterFcn :: #type (shapeIdA: ShapeId, shapeIdB: ShapeId, _context: *void) -> bool #c_call;

/// Prototype for a pre-solve callback.
/// This is called after a contact manifold is updated. This allows you to inspect a
/// manifold before it goes to the solver. If you are careful, you can modify the
/// manifold (e.g. modify the normal). You can set the manifold point count to zero disable
/// collision.
/// Notes:
/// - this function must be thread-safe
/// - this is only called if the shape has enabled pre-solve events
/// - this is called only for awake dynamic bodies
/// - this is not called for sensors
/// - the supplied manifold impulses are not reliable
/// @warning Do not attempt to modify the world inside this callback
/// @ingroup world
PreSolveFcn :: #type (shapeIdA: ShapeId, shapeIdB: ShapeId, manifold: *Manifold, _context: *void) -> void #c_call;

/// Prototype for a pre-continuous callback.
/// This is called when a time of impact event is computed in continuous collision. This function
/// can be used to skip the event. Unlike the pre-solve callback, this only supplies the point and normal.
/// At this stage of the solver the manifold may not exist or may be stale.
/// Notes:
/// - this function must be thread-safe
/// - this is only called if the shape has enabled pre-solve events
/// - this is called only for awake dynamic bodies
/// - this is not called for sensors
/// Return false if you want to disable the time of impact event.
/// @warning Do not attempt to modify the world inside this callback
/// @ingroup world
PreContinuousFcn :: #type (shapeIdA: ShapeId, shapeIdB: ShapeId, point: Pos, normal: Vec2, _context: *void) -> bool #c_call;

/// Prototype callback for overlap queries.
/// Called for each shape found in the query.
/// @see b2World_OverlapAABB
/// @return false to terminate the query.
/// @ingroup world
OverlapResultFcn :: #type (shapeId: ShapeId, _context: *void) -> bool #c_call;

/// Prototype callback for ray and shape casts.
/// Called for each shape found in the query. You control how the ray cast
/// proceeds by returning a float:
/// return -1: ignore this shape and continue
/// return 0: terminate the ray cast
/// return fraction: clip the ray to this point
/// return 1: don't clip the ray and continue
/// A cast with initial overlap will return a zero fraction and a zero normal.
/// @param shapeId the shape hit by the ray
/// @param point the point of initial intersection
/// @param normal the normal vector at the point of intersection, zero for a shape cast with initial overlap
/// @param fraction the fraction along the ray at the point of intersection, zero for a shape cast with initial overlap
/// @param context the user context
/// @return -1 to filter, 0 to terminate, fraction to clip the ray for closest hit, 1 to continue
/// @see b2World_CastRay
/// @ingroup world
CastResultFcn :: #type (shapeId: ShapeId, point: Pos, normal: Vec2, fraction: float, _context: *void) -> float #c_call;

// Used to collect collision planes for character movers.
// Return true to continue gathering planes.
PlaneResultFcn :: #type (shapeId: ShapeId, plane: *PlaneResult, _context: *void) -> bool #c_call;

/// These colors are used for debug draw and mostly match the named SVG colors.
/// See https://www.rapidtables.com/web/color/index.html
/// https://johndecember.com/html/spec/colorsvg.html
/// https://upload.wikimedia.org/wikipedia/commons/2/2b/SVG_Recognized_color_keyword_names.svg
HexColor :: enum s32 {
    AliceBlue            :: 15792383;
    AntiqueWhite         :: 16444375;
    Aqua                 :: 65535;
    Aquamarine           :: 8388564;
    Azure                :: 15794175;
    Beige                :: 16119260;
    Bisque               :: 16770244;
    Black                :: 0;
    BlanchedAlmond       :: 16772045;
    Blue                 :: 255;
    BlueViolet           :: 9055202;
    Brown                :: 10824234;
    Burlywood            :: 14596231;
    CadetBlue            :: 6266528;
    Chartreuse           :: 8388352;
    Chocolate            :: 13789470;
    Coral                :: 16744272;
    CornflowerBlue       :: 6591981;
    Cornsilk             :: 16775388;
    Crimson              :: 14423100;
    Cyan                 :: 65535;
    DarkBlue             :: 139;
    DarkCyan             :: 35723;
    DarkGoldenRod        :: 12092939;
    DarkGray             :: 11119017;
    DarkGreen            :: 25600;
    DarkKhaki            :: 12433259;
    DarkMagenta          :: 9109643;
    DarkOliveGreen       :: 5597999;
    DarkOrange           :: 16747520;
    DarkOrchid           :: 10040012;
    DarkRed              :: 9109504;
    DarkSalmon           :: 15308410;
    DarkSeaGreen         :: 9419919;
    DarkSlateBlue        :: 4734347;
    DarkSlateGray        :: 3100495;
    DarkTurquoise        :: 52945;
    DarkViolet           :: 9699539;
    DeepPink             :: 16716947;
    DeepSkyBlue          :: 49151;
    DimGray              :: 6908265;
    DodgerBlue           :: 2003199;
    FireBrick            :: 11674146;
    FloralWhite          :: 16775920;
    ForestGreen          :: 2263842;
    Fuchsia              :: 16711935;
    Gainsboro            :: 14474460;
    GhostWhite           :: 16316671;
    Gold                 :: 16766720;
    GoldenRod            :: 14329120;
    Gray                 :: 8421504;
    Green                :: 32768;
    GreenYellow          :: 11403055;
    HoneyDew             :: 15794160;
    HotPink              :: 16738740;
    IndianRed            :: 13458524;
    Indigo               :: 4915330;
    Ivory                :: 16777200;
    Khaki                :: 15787660;
    Lavender             :: 15132410;
    LavenderBlush        :: 16773365;
    LawnGreen            :: 8190976;
    LemonChiffon         :: 16775885;
    LightBlue            :: 11393254;
    LightCoral           :: 15761536;
    LightCyan            :: 14745599;
    LightGoldenRodYellow :: 16448210;
    LightGray            :: 13882323;
    LightGreen           :: 9498256;
    LightPink            :: 16758465;
    LightSalmon          :: 16752762;
    LightSeaGreen        :: 2142890;
    LightSkyBlue         :: 8900346;
    LightSlateGray       :: 7833753;
    LightSteelBlue       :: 11584734;
    LightYellow          :: 16777184;
    Lime                 :: 65280;
    LimeGreen            :: 3329330;
    Linen                :: 16445670;
    Magenta              :: 16711935;
    Maroon               :: 8388608;
    MediumAquaMarine     :: 6737322;
    MediumBlue           :: 205;
    MediumOrchid         :: 12211667;
    MediumPurple         :: 9662683;
    MediumSeaGreen       :: 3978097;
    MediumSlateBlue      :: 8087790;
    MediumSpringGreen    :: 64154;
    MediumTurquoise      :: 4772300;
    MediumVioletRed      :: 13047173;
    MidnightBlue         :: 1644912;
    MintCream            :: 16121850;
    MistyRose            :: 16770273;
    Moccasin             :: 16770229;
    NavajoWhite          :: 16768685;
    Navy                 :: 128;
    OldLace              :: 16643558;
    Olive                :: 8421376;
    OliveDrab            :: 7048739;
    Orange               :: 16753920;
    OrangeRed            :: 16729344;
    Orchid               :: 14315734;
    PaleGoldenRod        :: 15657130;
    PaleGreen            :: 10025880;
    PaleTurquoise        :: 11529966;
    PaleVioletRed        :: 14381203;
    PapayaWhip           :: 16773077;
    PeachPuff            :: 16767673;
    Peru                 :: 13468991;
    Pink                 :: 16761035;
    Plum                 :: 14524637;
    PowderBlue           :: 11591910;
    Purple               :: 8388736;
    RebeccaPurple        :: 6697881;
    Red                  :: 16711680;
    RosyBrown            :: 12357519;
    RoyalBlue            :: 4286945;
    SaddleBrown          :: 9127187;
    Salmon               :: 16416882;
    SandyBrown           :: 16032864;
    SeaGreen             :: 3050327;
    SeaShell             :: 16774638;
    Sienna               :: 10506797;
    Silver               :: 12632256;
    SkyBlue              :: 8900331;
    SlateBlue            :: 6970061;
    SlateGray            :: 7372944;
    Snow                 :: 16775930;
    SpringGreen          :: 65407;
    SteelBlue            :: 4620980;
    Tan                  :: 13808780;
    Teal                 :: 32896;
    Thistle              :: 14204888;
    Tomato               :: 16737095;
    Turquoise            :: 4251856;
    Violet               :: 15631086;
    Wheat                :: 16113331;
    White                :: 16777215;
    WhiteSmoke           :: 16119285;
    Yellow               :: 16776960;
    YellowGreen          :: 10145074;

    Box2DRed             :: 14430514;
    Box2DBlue            :: 3190463;
    Box2DGreen           :: 9226532;
    Box2DYellow          :: 16772748;

    b2_colorAliceBlue            :: AliceBlue;
    b2_colorAntiqueWhite         :: AntiqueWhite;
    b2_colorAqua                 :: Aqua;
    b2_colorAquamarine           :: Aquamarine;
    b2_colorAzure                :: Azure;
    b2_colorBeige                :: Beige;
    b2_colorBisque               :: Bisque;
    b2_colorBlack                :: Black;
    b2_colorBlanchedAlmond       :: BlanchedAlmond;
    b2_colorBlue                 :: Blue;
    b2_colorBlueViolet           :: BlueViolet;
    b2_colorBrown                :: Brown;
    b2_colorBurlywood            :: Burlywood;
    b2_colorCadetBlue            :: CadetBlue;
    b2_colorChartreuse           :: Chartreuse;
    b2_colorChocolate            :: Chocolate;
    b2_colorCoral                :: Coral;
    b2_colorCornflowerBlue       :: CornflowerBlue;
    b2_colorCornsilk             :: Cornsilk;
    b2_colorCrimson              :: Crimson;
    b2_colorCyan                 :: Cyan;
    b2_colorDarkBlue             :: DarkBlue;
    b2_colorDarkCyan             :: DarkCyan;
    b2_colorDarkGoldenRod        :: DarkGoldenRod;
    b2_colorDarkGray             :: DarkGray;
    b2_colorDarkGreen            :: DarkGreen;
    b2_colorDarkKhaki            :: DarkKhaki;
    b2_colorDarkMagenta          :: DarkMagenta;
    b2_colorDarkOliveGreen       :: DarkOliveGreen;
    b2_colorDarkOrange           :: DarkOrange;
    b2_colorDarkOrchid           :: DarkOrchid;
    b2_colorDarkRed              :: DarkRed;
    b2_colorDarkSalmon           :: DarkSalmon;
    b2_colorDarkSeaGreen         :: DarkSeaGreen;
    b2_colorDarkSlateBlue        :: DarkSlateBlue;
    b2_colorDarkSlateGray        :: DarkSlateGray;
    b2_colorDarkTurquoise        :: DarkTurquoise;
    b2_colorDarkViolet           :: DarkViolet;
    b2_colorDeepPink             :: DeepPink;
    b2_colorDeepSkyBlue          :: DeepSkyBlue;
    b2_colorDimGray              :: DimGray;
    b2_colorDodgerBlue           :: DodgerBlue;
    b2_colorFireBrick            :: FireBrick;
    b2_colorFloralWhite          :: FloralWhite;
    b2_colorForestGreen          :: ForestGreen;
    b2_colorFuchsia              :: Fuchsia;
    b2_colorGainsboro            :: Gainsboro;
    b2_colorGhostWhite           :: GhostWhite;
    b2_colorGold                 :: Gold;
    b2_colorGoldenRod            :: GoldenRod;
    b2_colorGray                 :: Gray;
    b2_colorGreen                :: Green;
    b2_colorGreenYellow          :: GreenYellow;
    b2_colorHoneyDew             :: HoneyDew;
    b2_colorHotPink              :: HotPink;
    b2_colorIndianRed            :: IndianRed;
    b2_colorIndigo               :: Indigo;
    b2_colorIvory                :: Ivory;
    b2_colorKhaki                :: Khaki;
    b2_colorLavender             :: Lavender;
    b2_colorLavenderBlush        :: LavenderBlush;
    b2_colorLawnGreen            :: LawnGreen;
    b2_colorLemonChiffon         :: LemonChiffon;
    b2_colorLightBlue            :: LightBlue;
    b2_colorLightCoral           :: LightCoral;
    b2_colorLightCyan            :: LightCyan;
    b2_colorLightGoldenRodYellow :: LightGoldenRodYellow;
    b2_colorLightGray            :: LightGray;
    b2_colorLightGreen           :: LightGreen;
    b2_colorLightPink            :: LightPink;
    b2_colorLightSalmon          :: LightSalmon;
    b2_colorLightSeaGreen        :: LightSeaGreen;
    b2_colorLightSkyBlue         :: LightSkyBlue;
    b2_colorLightSlateGray       :: LightSlateGray;
    b2_colorLightSteelBlue       :: LightSteelBlue;
    b2_colorLightYellow          :: LightYellow;
    b2_colorLime                 :: Lime;
    b2_colorLimeGreen            :: LimeGreen;
    b2_colorLinen                :: Linen;
    b2_colorMagenta              :: Magenta;
    b2_colorMaroon               :: Maroon;
    b2_colorMediumAquaMarine     :: MediumAquaMarine;
    b2_colorMediumBlue           :: MediumBlue;
    b2_colorMediumOrchid         :: MediumOrchid;
    b2_colorMediumPurple         :: MediumPurple;
    b2_colorMediumSeaGreen       :: MediumSeaGreen;
    b2_colorMediumSlateBlue      :: MediumSlateBlue;
    b2_colorMediumSpringGreen    :: MediumSpringGreen;
    b2_colorMediumTurquoise      :: MediumTurquoise;
    b2_colorMediumVioletRed      :: MediumVioletRed;
    b2_colorMidnightBlue         :: MidnightBlue;
    b2_colorMintCream            :: MintCream;
    b2_colorMistyRose            :: MistyRose;
    b2_colorMoccasin             :: Moccasin;
    b2_colorNavajoWhite          :: NavajoWhite;
    b2_colorNavy                 :: Navy;
    b2_colorOldLace              :: OldLace;
    b2_colorOlive                :: Olive;
    b2_colorOliveDrab            :: OliveDrab;
    b2_colorOrange               :: Orange;
    b2_colorOrangeRed            :: OrangeRed;
    b2_colorOrchid               :: Orchid;
    b2_colorPaleGoldenRod        :: PaleGoldenRod;
    b2_colorPaleGreen            :: PaleGreen;
    b2_colorPaleTurquoise        :: PaleTurquoise;
    b2_colorPaleVioletRed        :: PaleVioletRed;
    b2_colorPapayaWhip           :: PapayaWhip;
    b2_colorPeachPuff            :: PeachPuff;
    b2_colorPeru                 :: Peru;
    b2_colorPink                 :: Pink;
    b2_colorPlum                 :: Plum;
    b2_colorPowderBlue           :: PowderBlue;
    b2_colorPurple               :: Purple;
    b2_colorRebeccaPurple        :: RebeccaPurple;
    b2_colorRed                  :: Red;
    b2_colorRosyBrown            :: RosyBrown;
    b2_colorRoyalBlue            :: RoyalBlue;
    b2_colorSaddleBrown          :: SaddleBrown;
    b2_colorSalmon               :: Salmon;
    b2_colorSandyBrown           :: SandyBrown;
    b2_colorSeaGreen             :: SeaGreen;
    b2_colorSeaShell             :: SeaShell;
    b2_colorSienna               :: Sienna;
    b2_colorSilver               :: Silver;
    b2_colorSkyBlue              :: SkyBlue;
    b2_colorSlateBlue            :: SlateBlue;
    b2_colorSlateGray            :: SlateGray;
    b2_colorSnow                 :: Snow;
    b2_colorSpringGreen          :: SpringGreen;
    b2_colorSteelBlue            :: SteelBlue;
    b2_colorTan                  :: Tan;
    b2_colorTeal                 :: Teal;
    b2_colorThistle              :: Thistle;
    b2_colorTomato               :: Tomato;
    b2_colorTurquoise            :: Turquoise;
    b2_colorViolet               :: Violet;
    b2_colorWheat                :: Wheat;
    b2_colorWhite                :: White;
    b2_colorWhiteSmoke           :: WhiteSmoke;
    b2_colorYellow               :: Yellow;
    b2_colorYellowGreen          :: YellowGreen;

    b2_colorBox2DRed             :: Box2DRed;
    b2_colorBox2DBlue            :: Box2DBlue;
    b2_colorBox2DGreen           :: Box2DGreen;
    b2_colorBox2DYellow          :: Box2DYellow;
}

/// Get the visualization color assigned to a constraint graph color slot. The last index
/// (B2_GRAPH_COLOR_COUNT - 1) is the overflow color.
GetGraphColor :: (index: s32) -> HexColor #foreign box2d "b2GetGraphColor";

/// This struct holds callbacks you can implement to draw a Box2D world.
/// Callbacks receive world coordinates. In large world mode the translation is double precision so
/// it stays accurate far from the origin. Shift into your own camera frame inside the callbacks.
/// Initialize with b2DefaultDebugDraw.
/// @ingroup world
DebugDraw :: struct {
    /// Draw a closed polygon provided in CCW order.
    DrawPolygonFcn:      #type (transform: WorldTransform, vertices: *Vec2, vertexCount: s32, color: HexColor, _context: *void) -> void #c_call;

    /// Draw a solid closed polygon provided in CCW order.
    DrawSolidPolygonFcn: #type (transform: WorldTransform, vertices: *Vec2, vertexCount: s32, radius: float, color: HexColor, _context: *void) -> void #c_call;

    /// Draw a circle.
    DrawCircleFcn:       #type (center: Pos, radius: float, color: HexColor, _context: *void) -> void #c_call;

    /// Draw a solid circle.
    DrawSolidCircleFcn:  #type (transform: WorldTransform, center: Vec2, radius: float, color: HexColor, _context: *void) -> void #c_call;

    /// Draw a solid capsule.
    DrawSolidCapsuleFcn: #type (p1: Pos, p2: Pos, radius: float, color: HexColor, _context: *void) -> void #c_call;

    /// Draw a line segment.
    DrawLineFcn:         #type (p1: Pos, p2: Pos, color: HexColor, _context: *void) -> void #c_call;

    /// Draw a transform. Choose your own length scale.
    DrawTransformFcn:    #type (transform: WorldTransform, _context: *void) -> void #c_call;

    /// Draw a point.
    DrawPointFcn:        #type (p: Pos, size: float, color: HexColor, _context: *void) -> void #c_call;

    /// Draw a string in world space
    DrawStringFcn:       #type (p: Pos, s: *u8, color: HexColor, _context: *void) -> void #c_call;

    /// Draw a bounding box. With double precision enabled, the single precision bounding box
    /// gets increasing padding when moving far from the origin.
    DrawBoundsFcn:       #type (aabb: AABB, color: HexColor, _context: *void) -> void #c_call;

    /// World bounds to use for debug draw
    drawingBounds:       AABB;

    /// Scale to use when drawing forces
    forceScale:          float;

    /// Global scaling for joint drawing
    jointScale:          float;

    /// Option to draw contact points
    drawContacts:        bool;

    /// Draw anchor A for contact points (instead of anchorB)
    drawAnchorA:         bool;

    /// Option to draw shapes
    drawShapes:          bool;

    /// Option to draw chain shape normals
    drawChainNormals:    bool;

    /// Option to draw joints
    drawJoints:          bool;

    /// Option to draw additional information for joints
    drawJointExtras:     bool;

    /// Option to draw the bounding boxes for shapes
    drawBounds:          bool;

    /// Option to draw the mass and center of mass of dynamic bodies
    drawMass:            bool;

    /// Option to draw body names
    drawBodyNames:       bool;

    /// Option to visualize the graph coloring used for contacts and joints
    drawGraphColors:     bool;

    /// Option to draw contact feature ids
    drawContactFeatures: bool;

    /// Option to draw contact normals
    drawContactNormals:  bool;

    /// Option to draw contact normal forces
    drawContactForces:   bool;

    /// Option to draw contact friction forces
    drawFrictionForces:  bool;

    /// Option to draw islands as bounding boxes
    drawIslands:         bool;

    /// User context that is passed as an argument to drawing callback functions
    _context:            *void;
}

/// Use this to initialize your drawing interface. This allows you to implement a sub-set
/// of the drawing functions.
DefaultDebugDraw :: () -> DebugDraw #foreign box2d "b2DefaultDebugDraw";

/// Create a world for rigid body simulation. A world contains bodies, shapes, and constraints. You make create
/// up to 128 worlds. Each world is completely independent and may be simulated in parallel.
/// @return the world id.
CreateWorld :: (def: *WorldDef) -> WorldId #foreign box2d "b2CreateWorld";

/// Destroy a world
DestroyWorld :: (worldId: WorldId) -> void #foreign box2d "b2DestroyWorld";

/// World id validation. Provides validation for up to 64K allocations.
World_IsValid :: (id: WorldId) -> bool #foreign box2d "b2World_IsValid";

/// Simulate a world for one time step. This performs collision detection, integration, and constraint solution.
/// @param worldId The world to simulate
/// @param timeStep The amount of time to simulate, this should be a fixed number. Usually 1/60.
/// @param subStepCount The number of sub-steps, increasing the sub-step count can increase accuracy. Usually 4.
World_Step :: (worldId: WorldId, timeStep: float, subStepCount: s32) -> void #foreign box2d "b2World_Step";

/// Call this to draw shapes and other debug draw data
World_Draw :: (worldId: WorldId, draw: *DebugDraw) -> void #foreign box2d "b2World_Draw";

/// Call this to get the world bounds based on the union of all shape bounds.
World_GetBounds :: (worldId: WorldId) -> AABB #foreign box2d "b2World_GetBounds";

/// Get the body events for the current time step. The event data is transient. Do not store a reference to this data.
World_GetBodyEvents :: (worldId: WorldId) -> BodyEvents #foreign box2d "b2World_GetBodyEvents";

/// Get sensor events for the current time step. The event data is transient. Do not store a reference to this data.
World_GetSensorEvents :: (worldId: WorldId) -> SensorEvents #foreign box2d "b2World_GetSensorEvents";

/// Get contact events for this current time step. The event data is transient. Do not store a reference to this data.
World_GetContactEvents :: (worldId: WorldId) -> ContactEvents #foreign box2d "b2World_GetContactEvents";

/// Get the joint events for the current time step. The event data is transient. Do not store a reference to this data.
World_GetJointEvents :: (worldId: WorldId) -> JointEvents #foreign box2d "b2World_GetJointEvents";

/// Overlap test for all shapes that *potentially* overlap the provided AABB.
/// The AABB is relative to the origin, which keeps the test precise far from the world origin
/// in large world mode. Near the origin pass b2Pos_zero and a world AABB.
World_OverlapAABB :: (worldId: WorldId, origin: Pos, aabb: AABB, filter: QueryFilter, fcn: OverlapResultFcn, _context: *void) -> TreeStats #foreign box2d "b2World_OverlapAABB";

/// Overlap test for all shapes that overlap the provided shape proxy.
/// The proxy points are relative to the origin. Near the origin pass b2Pos_zero and world points.
World_OverlapShape :: (worldId: WorldId, origin: Pos, proxy: *ShapeProxy, filter: QueryFilter, fcn: OverlapResultFcn, _context: *void) -> TreeStats #foreign box2d "b2World_OverlapShape";

/// Cast a ray into the world to collect shapes in the path of the ray.
/// Your callback function controls whether you get the closest point, any point, or n-points.
/// @note The callback function may receive shapes in any order
/// @param worldId The world to cast the ray against
/// @param origin The start point of the ray
/// @param translation The translation of the ray from the start point to the end point
/// @param filter Contains bit flags to filter unwanted shapes from the results
/// @param fcn A user implemented callback function
/// @param context A user context that is passed along to the callback function
///	@return traversal performance counters
World_CastRay :: (worldId: WorldId, origin: Pos, translation: Vec2, filter: QueryFilter, fcn: CastResultFcn, _context: *void) -> TreeStats #foreign box2d "b2World_CastRay";

/// Cast a ray into the world to collect the closest hit. This is a convenience function. Ignores initial overlap.
/// This is less general than b2World_CastRay() and does not allow for custom filtering.
World_CastRayClosest :: (worldId: WorldId, origin: Pos, translation: Vec2, filter: QueryFilter) -> RayResult #foreign box2d "b2World_CastRayClosest";

/// Cast a shape through the world. Similar to a cast ray except that a shape is cast instead of a point.
/// The proxy points are relative to the origin. Callback points are world positions.
///	@see b2World_CastRay
World_CastShape :: (worldId: WorldId, origin: Pos, proxy: *ShapeProxy, translation: Vec2, filter: QueryFilter, fcn: CastResultFcn, _context: *void) -> TreeStats #foreign box2d "b2World_CastShape";

/// Cast a capsule mover through the world. This is a special shape cast that handles sliding along other shapes while reducing
/// clipping. The mover capsule is relative to the origin. Near the origin pass b2Pos_zero and a world capsule.
World_CastMover :: (worldId: WorldId, origin: Pos, mover: *Capsule, translation: Vec2, filter: QueryFilter) -> float #foreign box2d "b2World_CastMover";

/// Collide a capsule mover with the world, gathering collision planes that can be fed to b2SolvePlanes. Useful for
/// kinematic character movement. The mover capsule and the resulting planes are relative to the origin.
World_CollideMover :: (worldId: WorldId, origin: Pos, mover: *Capsule, filter: QueryFilter, fcn: PlaneResultFcn, _context: *void) -> void #foreign box2d "b2World_CollideMover";

/// Enable/disable sleep. If your application does not need sleeping, you can gain some performance
/// by disabling sleep completely at the world level.
/// @see b2WorldDef
World_EnableSleeping :: (worldId: WorldId, flag: bool) -> void #foreign box2d "b2World_EnableSleeping";

/// Is body sleeping enabled?
World_IsSleepingEnabled :: (worldId: WorldId) -> bool #foreign box2d "b2World_IsSleepingEnabled";

/// Enable/disable continuous collision between dynamic and static bodies. Generally you should keep continuous
/// collision enabled to prevent fast moving objects from going through static objects. The performance gain from
/// disabling continuous collision is minor.
/// @see b2WorldDef
World_EnableContinuous :: (worldId: WorldId, flag: bool) -> void #foreign box2d "b2World_EnableContinuous";

/// Is continuous collision enabled?
World_IsContinuousEnabled :: (worldId: WorldId) -> bool #foreign box2d "b2World_IsContinuousEnabled";

/// Adjust the restitution threshold. It is recommended not to make this value very small
/// because it will prevent bodies from sleeping. Usually in meters per second.
/// @see b2WorldDef
World_SetRestitutionThreshold :: (worldId: WorldId, value: float) -> void #foreign box2d "b2World_SetRestitutionThreshold";

/// Get the the restitution speed threshold. Usually in meters per second.
World_GetRestitutionThreshold :: (worldId: WorldId) -> float #foreign box2d "b2World_GetRestitutionThreshold";

/// Set the number of iterations used by the restitution solver.
/// @see B2_MAX_RESTITUTION_ITERATIONS
World_SetRestitutionIterations :: (worldId: WorldId, iterations: s32) -> void #foreign box2d "b2World_SetRestitutionIterations";

/// Get the number of iterations used by the restitution solver.
World_GetRestitutionIterations :: (worldId: WorldId) -> s32 #foreign box2d "b2World_GetRestitutionIterations";

/// Enable restitution propagation.
World_EnableRestitutionPropagation :: (worldId: WorldId, flag: bool) -> void #foreign box2d "b2World_EnableRestitutionPropagation";

/// Is restitution propagation enabled?
World_IsRestitutionPropagationEnabled :: (worldId: WorldId) -> bool #foreign box2d "b2World_IsRestitutionPropagationEnabled";

/// Adjust the hit event threshold. This controls the collision speed needed to generate a b2ContactHitEvent.
/// Usually in meters per second.
/// @see b2WorldDef::hitEventThreshold
World_SetHitEventThreshold :: (worldId: WorldId, value: float) -> void #foreign box2d "b2World_SetHitEventThreshold";

/// Get the the hit event speed threshold. Usually in meters per second.
World_GetHitEventThreshold :: (worldId: WorldId) -> float #foreign box2d "b2World_GetHitEventThreshold";

/// Register the custom filter callback. This is optional.
World_SetCustomFilterCallback :: (worldId: WorldId, fcn: CustomFilterFcn, _context: *void) -> void #foreign box2d "b2World_SetCustomFilterCallback";

/// Register the pre-solve and pre-continuous callback. This is optional.
World_SetPreSolveCallback :: (worldId: WorldId, preSolveFcn: PreSolveFcn, preContinuousFcn: PreContinuousFcn, _context: *void) -> void #foreign box2d "b2World_SetPreSolveCallback";

/// Set the gravity vector for the entire world. Box2D has no concept of an up direction and this
/// is left as a decision for the application. Usually in m/s^2.
/// @see b2WorldDef
World_SetGravity :: (worldId: WorldId, gravity: Vec2) -> void #foreign box2d "b2World_SetGravity";

/// Get the gravity vector
World_GetGravity :: (worldId: WorldId) -> Vec2 #foreign box2d "b2World_GetGravity";

/// Apply a radial explosion
/// @param worldId The world id
/// @param explosionDef The explosion definition
World_Explode :: (worldId: WorldId, explosionDef: *ExplosionDef) -> void #foreign box2d "b2World_Explode";

/// Adjust contact tuning parameters
/// @param worldId The world id
/// @param hertz The contact stiffness (cycles per second)
/// @param dampingRatio The contact bounciness with 1 being critical damping (non-dimensional)
/// @param pushSpeed The maximum contact constraint push out speed (meters per second)
/// @note Advanced feature
World_SetContactTuning :: (worldId: WorldId, hertz: float, dampingRatio: float, pushSpeed: float) -> void #foreign box2d "b2World_SetContactTuning";

/// Set the contact point recycling distance. Setting this to zero disables contact point recycling.
/// Usually in meters.
World_SetContactRecycleDistance :: (worldId: WorldId, recycleDistance: float) -> void #foreign box2d "b2World_SetContactRecycleDistance";

/// Get the contact point recycling distance. Usually in meters.
World_GetContactRecycleDistance :: (worldId: WorldId) -> float #foreign box2d "b2World_GetContactRecycleDistance";

/// Set the maximum linear speed. Usually in m/s.
World_SetMaximumLinearSpeed :: (worldId: WorldId, maximumLinearSpeed: float) -> void #foreign box2d "b2World_SetMaximumLinearSpeed";

/// Get the maximum linear speed. Usually in m/s.
World_GetMaximumLinearSpeed :: (worldId: WorldId) -> float #foreign box2d "b2World_GetMaximumLinearSpeed";

/// Enable/disable constraint warm starting. Advanced feature for testing. Disabling
/// warm starting greatly reduces stability and provides no performance gain.
World_EnableWarmStarting :: (worldId: WorldId, flag: bool) -> void #foreign box2d "b2World_EnableWarmStarting";

/// Is constraint warm starting enabled?
World_IsWarmStartingEnabled :: (worldId: WorldId) -> bool #foreign box2d "b2World_IsWarmStartingEnabled";

/// Enable the SSE2 fallback even when AVX2 is present. This is for testing.
/// Normally you should use the CMake build settings to disable AVX2.
World_EnableSSE2Fallback :: (worldId: WorldId, flag: bool) -> void #foreign box2d "b2World_EnableSSE2Fallback";

/// Get the number of awake bodies.
World_GetAwakeBodyCount :: (worldId: WorldId) -> s32 #foreign box2d "b2World_GetAwakeBodyCount";

/// Get the current world performance profile
World_GetProfile :: (worldId: WorldId) -> Profile #foreign box2d "b2World_GetProfile";

/// Get world counters and sizes
World_GetCounters :: (worldId: WorldId) -> Counters #foreign box2d "b2World_GetCounters";

/// Get max capacity. This can be used with b2WorldDef to avoid run-time allocations and copies
World_GetMaxCapacity :: (worldId: WorldId) -> Capacity #foreign box2d "b2World_GetMaxCapacity";

/// Set the user data pointer.
World_SetUserData :: (worldId: WorldId, userData: *void) -> void #foreign box2d "b2World_SetUserData";

/// Get the user data pointer.
World_GetUserData :: (worldId: WorldId) -> *void #foreign box2d "b2World_GetUserData";

/// Set the friction callback. Passing NULL resets to default.
World_SetFrictionCallback :: (worldId: WorldId, callback: FrictionCallback) -> void #foreign box2d "b2World_SetFrictionCallback";

/// Set the restitution callback. Passing NULL resets to default.
World_SetRestitutionCallback :: (worldId: WorldId, callback: RestitutionCallback) -> void #foreign box2d "b2World_SetRestitutionCallback";

/// Set the worker count. Must be between in the range [1, B2_MAX_WORKERS]
World_SetWorkerCount :: (worldId: WorldId, count: s32) -> void #foreign box2d "b2World_SetWorkerCount";

/// Get the worker count.
World_GetWorkerCount :: (worldId: WorldId) -> s32 #foreign box2d "b2World_GetWorkerCount";

/// Dump memory stats to box2d_memory.txt
World_DumpMemoryStats :: (worldId: WorldId) -> void #foreign box2d "b2World_DumpMemoryStats";

/// This is for internal testing
World_RebuildStaticTree :: (worldId: WorldId) -> void #foreign box2d "b2World_RebuildStaticTree";

/// Compute a deterministic hash of the simulation state: body transforms and velocities, contact and
/// joint impulses, and the index bookkeeping that drives the solve. Reproduces exactly across worker
/// counts and ignores struct padding and free slots, so two worlds that simulate identically always
/// agree. Use this to detect desyncs (for example rollback resimulation) instead of comparing
/// serialized world bytes, which carry non-canonical padding.
World_GetStateHash :: (worldId: WorldId) -> u64 #foreign box2d "b2World_GetStateHash";

Recording :: struct {}

/// Create a recording buffer. The buffer grows on demand. @p byteCapacity pre-sizes it to avoid
/// reallocations during a known-length session. Pass 0 for a small default.
/// @return A recording handle, freed with b2DestroyRecording
CreateRecording :: (byteCapacity: s32) -> *Recording #foreign box2d "b2CreateRecording";

/// Destroy a recording buffer and free its memory.
DestroyRecording :: (recording: *Recording) -> void #foreign box2d "b2DestroyRecording";

/// Get a pointer to the recorded bytes, for saving to a file or transmitting. Valid until the
/// next recording call or b2DestroyRecording.
Recording_GetData :: (recording: *Recording) -> *u8 #foreign box2d "b2Recording_GetData";

/// Get the number of recorded bytes.
Recording_GetSize :: (recording: *Recording) -> s32 #foreign box2d "b2Recording_GetSize";

/// Begin recording the world into @p recording. Serializes a snapshot of the current world as the
/// seed, then logs every mutating call. Call at a step boundary, before or after creating bodies.
/// Start before the first step to capture the whole session. No effect if already recording or if
/// the world is locked.
/// @param worldId The world to record
/// @param recording A recording buffer from b2CreateRecording
World_StartRecording :: (worldId: WorldId, recording: *Recording) -> void #foreign box2d "b2World_StartRecording";

/// Stop recording. The recording buffer keeps its bytes. Save and destroy it yourself.
/// @param worldId The world being recorded
World_StopRecording :: (worldId: WorldId) -> void #foreign box2d "b2World_StopRecording";

/// Save a recording buffer to a file. Convenience wrapper over your own file I/O.
/// @return false if the file could not be written
SaveRecordingToFile :: (recording: *Recording, path: *u8) -> bool #foreign box2d "b2SaveRecordingToFile";

/// Load a recording from a file into a new recording buffer. Convenience wrapper over your own
/// file I/O. Destroy the result with b2DestroyRecording.
/// @return NULL if the file is missing or unreadable
LoadRecordingFromFile :: (path: *u8) -> *Recording #foreign box2d "b2LoadRecordingFromFile";

/// Write a snapshot of the world's simulation state into a caller-owned buffer.
/// Call once with image == NULL to get the required size, then again with a buffer
/// of at least that size. Must be called at a step boundary.
/// @param worldId The world to snapshot
/// @param image Destination buffer, or NULL to query the size
/// @param capacity Size of image in bytes, ignored when querying
/// @return The number of bytes the snapshot needs. If it exceeds capacity nothing is written.
///         Returns 0 if the world is mid-step.
World_GetSnapshot :: (worldId: WorldId, image: *u8, capacity: s32) -> s32 #foreign box2d "b2World_GetSnapshot";

/// Restore a world's simulation state from a snapshot image, in place. The world keeps
/// its slot and generation, so this b2WorldId and any ids held from this same world stay
/// valid for objects that existed at the snapshot instant. Host wiring is preserved.
/// Restore into the same world the snapshot came from to keep held ids valid. Must be
/// called at a step boundary.
/// @param worldId The world to restore into
/// @param image A snapshot image produced by b2World_GetSnapshot
/// @param size Size of image in bytes
/// @return true on success. On a rejected image (bad magic, version, or layout) the world
///         is left unchanged. A corrupt payload detected after the rebuild begins returns
///         false and leaves the world unusable, so the caller must destroy it.
World_Restore :: (worldId: WorldId, image: *u8, size: s32) -> bool #foreign box2d "b2World_Restore";

/// Create a new world from a snapshot image. Use this to load a saved world when there is
/// no existing world to restore into. The new world gets a fresh slot and id, so ids held
/// from the origin world will not match it. Host wiring is reset to defaults.
/// @param image A snapshot image produced by b2World_GetSnapshot
/// @param size Size of image in bytes
/// @param workerCount Worker count for the new world. 0 uses the serial single-worker fallback.
/// @return The new world id, or b2_nullWorldId on failure.
CreateWorldFromSnapshot :: (image: *u8, size: s32, workerCount: s32) -> WorldId #foreign box2d "b2CreateWorldFromSnapshot";

/// Create a rigid body given a definition. No reference to the definition is retained. So you can create the definition
/// on the stack and pass it as a pointer.
/// @code{.c}
/// b2BodyDef bodyDef = b2DefaultBodyDef();
/// b2BodyId myBodyId = b2CreateBody(myWorldId, &bodyDef);
/// @endcode
/// @warning This function is locked during callbacks.
CreateBody :: (worldId: WorldId, def: *BodyDef) -> BodyId #foreign box2d "b2CreateBody";

/// Destroy a rigid body given an id. This destroys all shapes and joints attached to the body.
/// Do not keep references to the associated shapes and joints.
DestroyBody :: (bodyId: BodyId) -> void #foreign box2d "b2DestroyBody";

/// Body identifier validation. A valid body exists in a world and is non-null.
/// This can be used to detect orphaned ids. Provides validation for up to 64K allocations.
Body_IsValid :: (id: BodyId) -> bool #foreign box2d "b2Body_IsValid";

/// Get the body type: static, kinematic, or dynamic
Body_GetType :: (bodyId: BodyId) -> BodyType #foreign box2d "b2Body_GetType";

/// Change the body type. This is an expensive operation. This automatically updates the mass
/// properties regardless of the automatic mass setting.
Body_SetType :: (bodyId: BodyId, type: BodyType) -> void #foreign box2d "b2Body_SetType";

/// Set the body name. Up to 31 characters excluding 0 termination.
Body_SetName :: (bodyId: BodyId, name: *u8) -> void #foreign box2d "b2Body_SetName";

/// Get the body name.
Body_GetName :: (bodyId: BodyId) -> *u8 #foreign box2d "b2Body_GetName";

/// Set the user data for a body
Body_SetUserData :: (bodyId: BodyId, userData: *void) -> void #foreign box2d "b2Body_SetUserData";

/// Get the user data stored in a body
Body_GetUserData :: (bodyId: BodyId) -> *void #foreign box2d "b2Body_GetUserData";

/// Get the world position of a body. This is the location of the body origin.
Body_GetPosition :: (bodyId: BodyId) -> Pos #foreign box2d "b2Body_GetPosition";

/// Get the world rotation of a body as a cosine/sine pair (complex number)
Body_GetRotation :: (bodyId: BodyId) -> Rot #foreign box2d "b2Body_GetRotation";

/// Get the world transform of a body.
Body_GetTransform :: (bodyId: BodyId) -> WorldTransform #foreign box2d "b2Body_GetTransform";

/// Set the world transform of a body. This acts as a teleport and is fairly expensive.
/// @note Generally you should create a body with then intended transform.
/// @see b2BodyDef::position and b2BodyDef::rotation
Body_SetTransform :: (bodyId: BodyId, position: Pos, rotation: Rot) -> void #foreign box2d "b2Body_SetTransform";

/// Get a local point on a body given a world point
Body_GetLocalPoint :: (bodyId: BodyId, worldPoint: Pos) -> Vec2 #foreign box2d "b2Body_GetLocalPoint";

/// Get a world point on a body given a local point
Body_GetWorldPoint :: (bodyId: BodyId, localPoint: Vec2) -> Pos #foreign box2d "b2Body_GetWorldPoint";

/// Get a local vector on a body given a world vector
Body_GetLocalVector :: (bodyId: BodyId, worldVector: Vec2) -> Vec2 #foreign box2d "b2Body_GetLocalVector";

/// Get a world vector on a body given a local vector
Body_GetWorldVector :: (bodyId: BodyId, localVector: Vec2) -> Vec2 #foreign box2d "b2Body_GetWorldVector";

/// Get the linear velocity of a body's center of mass. Usually in meters per second.
Body_GetLinearVelocity :: (bodyId: BodyId) -> Vec2 #foreign box2d "b2Body_GetLinearVelocity";

/// Get the angular velocity of a body in radians per second
Body_GetAngularVelocity :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetAngularVelocity";

/// Set the linear velocity of a body. Usually in meters per second.
Body_SetLinearVelocity :: (bodyId: BodyId, linearVelocity: Vec2) -> void #foreign box2d "b2Body_SetLinearVelocity";

/// Set the angular velocity of a body in radians per second
Body_SetAngularVelocity :: (bodyId: BodyId, angularVelocity: float) -> void #foreign box2d "b2Body_SetAngularVelocity";

/// Set the velocity to reach the given transform after a given time step.
/// The result will be close but maybe not exact. This is meant for kinematic bodies.
/// The target is not applied if the velocity would be below the sleep threshold and
/// the body is currently asleep.
/// @param bodyId The body id
/// @param target The target transform for the body
/// @param timeStep The time step of the next call to b2World_Step
/// @param wake Option to wake the body or not
Body_SetTargetTransform :: (bodyId: BodyId, target: WorldTransform, timeStep: float, wake: bool) -> void #foreign box2d "b2Body_SetTargetTransform";

/// Get the linear velocity of a local point attached to a body. Usually in meters per second.
Body_GetLocalPointVelocity :: (bodyId: BodyId, localPoint: Vec2) -> Vec2 #foreign box2d "b2Body_GetLocalPointVelocity";

/// Get the linear velocity of a world point attached to a body. Usually in meters per second.
Body_GetWorldPointVelocity :: (bodyId: BodyId, worldPoint: Pos) -> Vec2 #foreign box2d "b2Body_GetWorldPointVelocity";

/// Apply a force at a world point. If the force is not applied at the center of mass,
/// it will generate a torque and affect the angular velocity. This optionally wakes up the body.
/// The force is ignored if the body is not awake.
/// @param bodyId The body id
/// @param force The world force vector, usually in newtons (N)
/// @param point The world position of the point of application
/// @param wake Option to wake up the body
Body_ApplyForce :: (bodyId: BodyId, force: Vec2, point: Pos, wake: bool) -> void #foreign box2d "b2Body_ApplyForce";

/// Apply a force to the center of mass. This optionally wakes up the body.
/// The force is ignored if the body is not awake.
/// @param bodyId The body id
/// @param force the world force vector, usually in newtons (N).
/// @param wake also wake up the body
Body_ApplyForceToCenter :: (bodyId: BodyId, force: Vec2, wake: bool) -> void #foreign box2d "b2Body_ApplyForceToCenter";

/// Apply a torque. This affects the angular velocity without affecting the linear velocity.
/// This optionally wakes the body. The torque is ignored if the body is not awake.
/// @param bodyId The body id
/// @param torque about the z-axis (out of the screen), usually in N*m.
/// @param wake also wake up the body
Body_ApplyTorque :: (bodyId: BodyId, torque: float, wake: bool) -> void #foreign box2d "b2Body_ApplyTorque";

/// Clear the force and torque on this body. Forces and torques are automatically cleared after each world
/// step. So this only needs to be called if the application wants to remove the effect of previous
/// calls to apply forces and torques before the world step is called.
/// @param bodyId The body id
Body_ClearForces :: (bodyId: BodyId) -> void #foreign box2d "b2Body_ClearForces";

/// Apply an impulse at a point. This immediately modifies the velocity.
/// It also modifies the angular velocity if the point of application
/// is not at the center of mass. This optionally wakes the body.
/// The impulse is ignored if the body is not awake.
/// @param bodyId The body id
/// @param impulse the world impulse vector, usually in N*s or kg*m/s.
/// @param point the world position of the point of application.
/// @param wake also wake up the body
/// @warning This should be used for one-shot impulses. If you need a steady force,
/// use a force instead, which will work better with the sub-stepping solver.
Body_ApplyLinearImpulse :: (bodyId: BodyId, impulse: Vec2, point: Pos, wake: bool) -> void #foreign box2d "b2Body_ApplyLinearImpulse";

/// Apply an impulse to the center of mass. This immediately modifies the velocity.
/// The impulse is ignored if the body is not awake. This optionally wakes the body.
/// @param bodyId The body id
/// @param impulse the world impulse vector, usually in N*s or kg*m/s.
/// @param wake also wake up the body
/// @warning This should be used for one-shot impulses. If you need a steady force,
/// use a force instead, which will work better with the sub-stepping solver.
Body_ApplyLinearImpulseToCenter :: (bodyId: BodyId, impulse: Vec2, wake: bool) -> void #foreign box2d "b2Body_ApplyLinearImpulseToCenter";

/// Apply an angular impulse. The impulse is ignored if the body is not awake.
/// This optionally wakes the body.
/// @param bodyId The body id
/// @param impulse the angular impulse, usually in units of kg*m*m/s
/// @param wake also wake up the body
/// @warning This should be used for one-shot impulses. If you need a steady torque,
/// use a torque instead, which will work better with the sub-stepping solver.
Body_ApplyAngularImpulse :: (bodyId: BodyId, impulse: float, wake: bool) -> void #foreign box2d "b2Body_ApplyAngularImpulse";

/// Get the mass of the body, usually in kilograms
Body_GetMass :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetMass";

/// Get the rotational inertia of the body, usually in kg*m^2
Body_GetRotationalInertia :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetRotationalInertia";

/// Get the center of mass position of the body in local space.
Body_GetLocalCenter :: (bodyId: BodyId) -> Vec2 #foreign box2d "b2Body_GetLocalCenter";

/// Get the center of mass position of the body in world space.
Body_GetWorldCenter :: (bodyId: BodyId) -> Pos #foreign box2d "b2Body_GetWorldCenter";

/// Override the body's mass properties. Normally this is computed automatically using the
/// shape geometry and density. This information is lost if a shape is added or removed or if the
/// body type changes.
/// If motion locks are used to fix rotation then the rotational inertia value is ignored and
/// rotational inertia remains fixed at zero.
Body_SetMassData :: (bodyId: BodyId, massData: MassData) -> void #foreign box2d "b2Body_SetMassData";

/// Get the mass data for a body
Body_GetMassData :: (bodyId: BodyId) -> MassData #foreign box2d "b2Body_GetMassData";

/// This updates the mass properties to the sum of the mass properties of the shapes.
/// This normally does not need to be called unless you called SetMassData to override
/// the mass and you later want to reset the mass.
/// You may also use this when automatic mass computation has been disabled.
/// You should call this regardless of body type.
/// Note that sensor shapes may have mass.
Body_UpdateMassFromShapes :: (bodyId: BodyId) -> void #foreign box2d "b2Body_UpdateMassFromShapes";

/// Adjust the linear damping. Normally this is set in b2BodyDef before creation.
Body_SetLinearDamping :: (bodyId: BodyId, linearDamping: float) -> void #foreign box2d "b2Body_SetLinearDamping";

/// Get the current linear damping.
Body_GetLinearDamping :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetLinearDamping";

/// Adjust the angular damping. Normally this is set in b2BodyDef before creation.
Body_SetAngularDamping :: (bodyId: BodyId, angularDamping: float) -> void #foreign box2d "b2Body_SetAngularDamping";

/// Get the current angular damping.
Body_GetAngularDamping :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetAngularDamping";

/// Adjust the gravity scale. Normally this is set in b2BodyDef before creation.
/// @see b2BodyDef::gravityScale
Body_SetGravityScale :: (bodyId: BodyId, gravityScale: float) -> void #foreign box2d "b2Body_SetGravityScale";

/// Get the current gravity scale
Body_GetGravityScale :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetGravityScale";

/// @return true if this body is awake
Body_IsAwake :: (bodyId: BodyId) -> bool #foreign box2d "b2Body_IsAwake";

/// Wake a body from sleep. This wakes the entire island the body is touching.
/// @warning Putting a body to sleep will put the entire island of bodies touching this body to sleep,
/// which can be expensive and possibly unintuitive.
Body_SetAwake :: (bodyId: BodyId, awake: bool) -> void #foreign box2d "b2Body_SetAwake";

/// Wake bodies touching this body. Works for static bodies.
Body_WakeTouching :: (bodyId: BodyId) -> void #foreign box2d "b2Body_WakeTouching";

/// Enable or disable sleeping for this body. If sleeping is disabled the body will wake (and the entire island).
Body_EnableSleep :: (bodyId: BodyId, enableSleep: bool) -> void #foreign box2d "b2Body_EnableSleep";

/// Returns true if sleeping is enabled for this body
Body_IsSleepEnabled :: (bodyId: BodyId) -> bool #foreign box2d "b2Body_IsSleepEnabled";

/// Set the sleep threshold, usually in meters per second
Body_SetSleepThreshold :: (bodyId: BodyId, sleepThreshold: float) -> void #foreign box2d "b2Body_SetSleepThreshold";

/// Get the sleep threshold, usually in meters per second.
Body_GetSleepThreshold :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetSleepThreshold";

/// Set the continuous collision safety factor. Smaller is safer but can lead to hitching. Recommended range [0.01, 0.5]. Non-dimensional.
Body_SetSafetyFactor :: (bodyId: BodyId, safetyFactor: float) -> void #foreign box2d "b2Body_SetSafetyFactor";

/// Get the continuous collision safety factor. Non-dimensional.
Body_GetSafetyFactor :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetSafetyFactor";

/// Returns true if this body is enabled
Body_IsEnabled :: (bodyId: BodyId) -> bool #foreign box2d "b2Body_IsEnabled";

/// Disable a body by removing it completely from the simulation. This is expensive.
Body_Disable :: (bodyId: BodyId) -> void #foreign box2d "b2Body_Disable";

/// Enable a body by adding it to the simulation. This is expensive.
Body_Enable :: (bodyId: BodyId) -> void #foreign box2d "b2Body_Enable";

/// Set the motion locks on this body. This causes mass properties to be recomputed because
/// fixed rotation sets the rotational inertia to zero.
Body_SetMotionLocks :: (bodyId: BodyId, locks: MotionLocks) -> void #foreign box2d "b2Body_SetMotionLocks";

/// Get the motion locks for this body.
Body_GetMotionLocks :: (bodyId: BodyId) -> MotionLocks #foreign box2d "b2Body_GetMotionLocks";

/// Set this body to be a bullet. A bullet does continuous collision detection
/// against dynamic bodies (but not other bullets).
Body_SetBullet :: (bodyId: BodyId, flag: bool) -> void #foreign box2d "b2Body_SetBullet";

/// Is this body a bullet?
Body_IsBullet :: (bodyId: BodyId) -> bool #foreign box2d "b2Body_IsBullet";

/// Enable or disable contact recycling for this body. Contact recycling is a performance optimization
/// that reuses contact manifolds when bodies move slightly. Disabling it can avoid ghost collisions
/// on characters at the cost of higher per-step work. Existing contacts retain their prior setting;
/// only contacts created after this call see the new value.
/// @see b2BodyDef::enableContactRecycling
Body_EnableContactRecycling :: (bodyId: BodyId, flag: bool) -> void #foreign box2d "b2Body_EnableContactRecycling";

/// Is contact recycling enabled on this body?
Body_IsContactRecyclingEnabled :: (bodyId: BodyId) -> bool #foreign box2d "b2Body_IsContactRecyclingEnabled";

/// Enable/disable contact events on all shapes.
/// @see b2ShapeDef::enableContactEvents
/// @warning changing this at runtime may cause mismatched begin/end touch events
Body_EnableContactEvents :: (bodyId: BodyId, flag: bool) -> void #foreign box2d "b2Body_EnableContactEvents";

/// Enable/disable hit events on all shapes
/// @see b2ShapeDef::enableHitEvents
Body_EnableHitEvents :: (bodyId: BodyId, flag: bool) -> void #foreign box2d "b2Body_EnableHitEvents";

/// Get the world that owns this body
Body_GetWorld :: (bodyId: BodyId) -> WorldId #foreign box2d "b2Body_GetWorld";

/// Get the number of shapes on this body
Body_GetShapeCount :: (bodyId: BodyId) -> s32 #foreign box2d "b2Body_GetShapeCount";

/// Get the shape ids for all shapes on this body, up to the provided capacity.
/// @returns the number of shape ids stored in the user array
Body_GetShapes :: (bodyId: BodyId, shapeArray: *ShapeId, capacity: s32) -> s32 #foreign box2d "b2Body_GetShapes";

/// Get the number of joints on this body
Body_GetJointCount :: (bodyId: BodyId) -> s32 #foreign box2d "b2Body_GetJointCount";

/// Get the joint ids for all joints on this body, up to the provided capacity
/// @returns the number of joint ids stored in the user array
Body_GetJoints :: (bodyId: BodyId, jointArray: *JointId, capacity: s32) -> s32 #foreign box2d "b2Body_GetJoints";

/// Get the maximum capacity required for retrieving all the touching contacts on a body
Body_GetContactCapacity :: (bodyId: BodyId) -> s32 #foreign box2d "b2Body_GetContactCapacity";

/// Get the touching contact data for a body.
/// @note Box2D uses speculative collision so some contact points may be separated.
/// @returns the number of elements filled in the provided array
/// @warning do not ignore the return value, it specifies the valid number of elements
Body_GetContactData :: (bodyId: BodyId, contactData: *ContactData, capacity: s32) -> s32 #foreign box2d "b2Body_GetContactData";

/// Get the current world AABB that contains all the attached shapes. Note that this may not encompass the body origin.
/// If there are no shapes attached then the returned AABB is empty and centered on the body origin.
Body_ComputeAABB :: (bodyId: BodyId) -> AABB #foreign box2d "b2Body_ComputeAABB";

/// The minimum distance from any point on the body shapes to the center of mass.
Body_GetMinExtent :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetMinExtent";

/// The maximum distance from any point on the body shapes to the center of mass.
Body_GetMaxExtent :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetMaxExtent";

/// The maximum distance from any point on the body shapes to the body origin. Conservative.
Body_GetMaxExtentOrigin :: (bodyId: BodyId) -> float #foreign box2d "b2Body_GetMaxExtentOrigin";

/// Create a circle shape and attach it to a body. The shape definition and geometry are fully cloned.
/// Contacts are not created until the next time step.
/// @return the shape id for accessing the shape
CreateCircleShape :: (bodyId: BodyId, def: *ShapeDef, circle: *Circle) -> ShapeId #foreign box2d "b2CreateCircleShape";

/// Create a line segment shape and attach it to a body. The shape definition and geometry are fully cloned.
/// Contacts are not created until the next time step.
/// @return the shape id or b2_nullShapeId if the segment is too short.
CreateSegmentShape :: (bodyId: BodyId, def: *ShapeDef, segment: *Segment) -> ShapeId #foreign box2d "b2CreateSegmentShape";

/// Create an orphaned chain segment shape and attach it to a body. The shape definition and
/// geometry are fully cloned. The caller is responsible for the segment's ghost vertices and
/// lifetime. The segment is not owned by any b2ChainShape (b2Shape_GetParentChain returns
/// b2_nullChainId). Contacts are not created until the next time step.
/// @return the shape id, or b2_nullShapeId if the segment is too short.
CreateChainSegmentShape :: (bodyId: BodyId, def: *ShapeDef, chainSegment: *ChainSegment) -> ShapeId #foreign box2d "b2CreateChainSegmentShape";

/// Create a capsule shape and attach it to a body. The shape definition and geometry are fully cloned.
/// Contacts are not created until the next time step.
/// @return the shape id for accessing the shape, this will be b2_nullShapeId if the length is too small.
CreateCapsuleShape :: (bodyId: BodyId, def: *ShapeDef, capsule: *Capsule) -> ShapeId #foreign box2d "b2CreateCapsuleShape";

/// Create a polygon shape and attach it to a body. The shape definition and geometry are fully cloned.
/// Contacts are not created until the next time step.
/// @return the shape id for accessing the shape
CreatePolygonShape :: (bodyId: BodyId, def: *ShapeDef, polygon: *Polygon) -> ShapeId #foreign box2d "b2CreatePolygonShape";

/// Destroy a shape. You may defer the body mass update which can improve performance if several shapes on a
///	body are destroyed at once.
///	@see b2Body_UpdateMassFromShapes
DestroyShape :: (shapeId: ShapeId, updateBodyMass: bool) -> void #foreign box2d "b2DestroyShape";

/// Shape identifier validation. Provides validation for up to 64K allocations.
Shape_IsValid :: (id: ShapeId) -> bool #foreign box2d "b2Shape_IsValid";

/// Get the type of a shape
Shape_GetType :: (shapeId: ShapeId) -> ShapeType #foreign box2d "b2Shape_GetType";

/// Get the id of the body that a shape is attached to
Shape_GetBody :: (shapeId: ShapeId) -> BodyId #foreign box2d "b2Shape_GetBody";

/// Get the world that owns this shape
Shape_GetWorld :: (shapeId: ShapeId) -> WorldId #foreign box2d "b2Shape_GetWorld";

/// Returns true if the shape is a sensor. It is not possible to change a shape
/// from sensor to solid dynamically because this breaks the contract for
/// sensor events.
Shape_IsSensor :: (shapeId: ShapeId) -> bool #foreign box2d "b2Shape_IsSensor";

/// Set the user data for a shape
Shape_SetUserData :: (shapeId: ShapeId, userData: *void) -> void #foreign box2d "b2Shape_SetUserData";

/// Get the user data for a shape. This is useful when you get a shape id
/// from an event or query.
Shape_GetUserData :: (shapeId: ShapeId) -> *void #foreign box2d "b2Shape_GetUserData";

/// Set the mass density of a shape, usually in kg/m^2.
/// This will optionally update the mass properties on the parent body.
/// @see b2ShapeDef::density, b2Body_UpdateMassFromShapes
Shape_SetDensity :: (shapeId: ShapeId, density: float, updateBodyMass: bool) -> void #foreign box2d "b2Shape_SetDensity";

/// Get the density of a shape, usually in kg/m^2
Shape_GetDensity :: (shapeId: ShapeId) -> float #foreign box2d "b2Shape_GetDensity";

/// Set the friction on a shape
Shape_SetFriction :: (shapeId: ShapeId, friction: float) -> void #foreign box2d "b2Shape_SetFriction";

/// Get the friction of a shape
Shape_GetFriction :: (shapeId: ShapeId) -> float #foreign box2d "b2Shape_GetFriction";

/// Set the shape restitution (bounciness)
Shape_SetRestitution :: (shapeId: ShapeId, restitution: float) -> void #foreign box2d "b2Shape_SetRestitution";

/// Get the shape restitution
Shape_GetRestitution :: (shapeId: ShapeId) -> float #foreign box2d "b2Shape_GetRestitution";

/// Set the user material identifier
Shape_SetUserMaterial :: (shapeId: ShapeId, material: u64) -> void #foreign box2d "b2Shape_SetUserMaterial";

/// Get the user material identifier
Shape_GetUserMaterial :: (shapeId: ShapeId) -> u64 #foreign box2d "b2Shape_GetUserMaterial";

/// Set the shape surface material
Shape_SetSurfaceMaterial :: (shapeId: ShapeId, surfaceMaterial: *SurfaceMaterial) -> void #foreign box2d "b2Shape_SetSurfaceMaterial";

/// Get the shape surface material
Shape_GetSurfaceMaterial :: (shapeId: ShapeId) -> SurfaceMaterial #foreign box2d "b2Shape_GetSurfaceMaterial";

/// Get the shape filter
Shape_GetFilter :: (shapeId: ShapeId) -> Filter #foreign box2d "b2Shape_GetFilter";

/// Set the current filter. This is almost as expensive as recreating the shape. This may cause
/// contacts to be immediately destroyed. However contacts are not created until the next world step.
/// Sensor overlap state is also not updated until the next world step.
/// @see b2ShapeDef::filter
Shape_SetFilter :: (shapeId: ShapeId, filter: Filter) -> void #foreign box2d "b2Shape_SetFilter";

/// Enable sensor events for this shape.
/// @see b2ShapeDef::enableSensorEvents
Shape_EnableSensorEvents :: (shapeId: ShapeId, flag: bool) -> void #foreign box2d "b2Shape_EnableSensorEvents";

/// Returns true if sensor events are enabled.
Shape_AreSensorEventsEnabled :: (shapeId: ShapeId) -> bool #foreign box2d "b2Shape_AreSensorEventsEnabled";

/// Enable contact events for this shape. Only applies to kinematic and dynamic bodies. Ignored for sensors.
/// @see b2ShapeDef::enableContactEvents
/// @warning changing this at run-time may lead to lost begin/end events
Shape_EnableContactEvents :: (shapeId: ShapeId, flag: bool) -> void #foreign box2d "b2Shape_EnableContactEvents";

/// Returns true if contact events are enabled
Shape_AreContactEventsEnabled :: (shapeId: ShapeId) -> bool #foreign box2d "b2Shape_AreContactEventsEnabled";

/// Enable pre-solve contact events for this shape. Only applies to dynamic bodies. These are expensive
/// and must be carefully handled due to multithreading. Ignored for sensors.
/// @see b2PreSolveFcn
Shape_EnablePreSolveEvents :: (shapeId: ShapeId, flag: bool) -> void #foreign box2d "b2Shape_EnablePreSolveEvents";

/// Returns true if pre-solve events are enabled
Shape_ArePreSolveEventsEnabled :: (shapeId: ShapeId) -> bool #foreign box2d "b2Shape_ArePreSolveEventsEnabled";

/// Enable contact hit events for this shape. Ignored for sensors.
/// @see b2WorldDef.hitEventThreshold
Shape_EnableHitEvents :: (shapeId: ShapeId, flag: bool) -> void #foreign box2d "b2Shape_EnableHitEvents";

/// Returns true if hit events are enabled
Shape_AreHitEventsEnabled :: (shapeId: ShapeId) -> bool #foreign box2d "b2Shape_AreHitEventsEnabled";

/// Test a world point for overlap with a shape
Shape_TestPoint :: (shapeId: ShapeId, point: Pos) -> bool #foreign box2d "b2Shape_TestPoint";

/// Ray cast a single shape. The ray starts at the origin and extends by the translation. The output
/// point is a world position.
Shape_RayCast :: (shapeId: ShapeId, origin: Pos, translation: Vec2) -> WorldCastOutput #foreign box2d "b2Shape_RayCast";

/// Get a copy of the shape's circle. Asserts the type is correct.
Shape_GetCircle :: (shapeId: ShapeId) -> Circle #foreign box2d "b2Shape_GetCircle";

/// Get a copy of the shape's line segment. Asserts the type is correct.
Shape_GetSegment :: (shapeId: ShapeId) -> Segment #foreign box2d "b2Shape_GetSegment";

/// Get a copy of the shape's chain segment. These come from chain shapes.
/// Asserts the type is correct.
Shape_GetChainSegment :: (shapeId: ShapeId) -> ChainSegment #foreign box2d "b2Shape_GetChainSegment";

/// Get a copy of the shape's capsule. Asserts the type is correct.
Shape_GetCapsule :: (shapeId: ShapeId) -> Capsule #foreign box2d "b2Shape_GetCapsule";

/// Get a copy of the shape's convex polygon. Asserts the type is correct.
Shape_GetPolygon :: (shapeId: ShapeId) -> Polygon #foreign box2d "b2Shape_GetPolygon";

/// Allows you to change a shape to be a circle or update the current circle.
/// This does not modify the mass properties.
/// @see b2Body_UpdateMassFromShapes
Shape_SetCircle :: (shapeId: ShapeId, circle: *Circle) -> void #foreign box2d "b2Shape_SetCircle";

/// Allows you to change a shape to be a capsule or update the current capsule.
/// This does not modify the mass properties.
/// @see b2Body_UpdateMassFromShapes
Shape_SetCapsule :: (shapeId: ShapeId, capsule: *Capsule) -> void #foreign box2d "b2Shape_SetCapsule";

/// Allows you to change a shape to be a segment or update the current segment.
Shape_SetSegment :: (shapeId: ShapeId, segment: *Segment) -> void #foreign box2d "b2Shape_SetSegment";

/// Allows you to change a shape to be a polygon or update the current polygon.
/// This does not modify the mass properties.
/// @see b2Body_UpdateMassFromShapes
Shape_SetPolygon :: (shapeId: ShapeId, polygon: *Polygon) -> void #foreign box2d "b2Shape_SetPolygon";

/// Allows you to change a shape to be an orphaned chain segment or update the current chain
/// segment, including its ghost vertices. The chainId on the input is ignored. The resulting
/// shape is always orphaned. Asserts if the shape is already a chain segment
/// owned by a b2ChainShape (chainId != B2_NULL_INDEX).
Shape_SetChainSegment :: (shapeId: ShapeId, chainSegment: *ChainSegment) -> void #foreign box2d "b2Shape_SetChainSegment";

/// Get the parent chain id if the shape type is a chain segment, otherwise
/// returns b2_nullChainId.
Shape_GetParentChain :: (shapeId: ShapeId) -> ChainId #foreign box2d "b2Shape_GetParentChain";

/// Get the maximum capacity required for retrieving all the touching contacts on a shape
Shape_GetContactCapacity :: (shapeId: ShapeId) -> s32 #foreign box2d "b2Shape_GetContactCapacity";

/// Get the touching contact data for a shape. The provided shapeId will be either shapeIdA or shapeIdB on the contact data.
/// @note Box2D uses speculative collision so some contact points may be separated.
/// @returns the number of elements filled in the provided array
/// @warning do not ignore the return value, it specifies the valid number of elements
Shape_GetContactData :: (shapeId: ShapeId, contactData: *ContactData, capacity: s32) -> s32 #foreign box2d "b2Shape_GetContactData";

/// Get the maximum capacity required for retrieving all the overlapped shapes on a sensor shape.
/// This returns 0 if the provided shape is not a sensor.
/// @param shapeId the id of a sensor shape
/// @returns the required capacity to get all the overlaps in b2Shape_GetSensorData
Shape_GetSensorCapacity :: (shapeId: ShapeId) -> s32 #foreign box2d "b2Shape_GetSensorCapacity";

/// Get the overlap data for a sensor shape computed the previous world step.
/// @param shapeId the id of a sensor shape
/// @param visitorIds a user allocated array that is filled with the overlapping shapes (visitors)
/// @param capacity the capacity of overlappedShapes
/// @returns the number of elements filled in the provided array
/// @warning do not ignore the return value, it specifies the valid number of elements
/// @warning overlaps may contain destroyed shapes so use b2Shape_IsValid to confirm each overlap
Shape_GetSensorData :: (shapeId: ShapeId, visitorIds: *ShapeId, capacity: s32) -> s32 #foreign box2d "b2Shape_GetSensorData";

/// Get the current world AABB
Shape_GetAABB :: (shapeId: ShapeId) -> AABB #foreign box2d "b2Shape_GetAABB";

/// Compute the mass data for a shape
Shape_ComputeMassData :: (shapeId: ShapeId) -> MassData #foreign box2d "b2Shape_ComputeMassData";

/// Get the closest point on a shape to a target point. Target and result are world positions.
/// todo need sample
Shape_GetClosestPoint :: (shapeId: ShapeId, target: Pos) -> Pos #foreign box2d "b2Shape_GetClosestPoint";

/// Apply a wind force to the body for this shape using the density of air. This considers
/// the projected area of the shape in the wind direction. This also considers
/// the relative velocity of the shape.
/// @param shapeId the shape id
/// @param wind the wind velocity in world space
/// @param drag the drag coefficient, the force that opposes the relative velocity
/// @param lift the lift coefficient, the force that is perpendicular to the relative velocity
/// @param wake should this wake the body
Shape_ApplyWind :: (shapeId: ShapeId, wind: Vec2, drag: float, lift: float, wake: bool) -> void #foreign box2d "b2Shape_ApplyWind";

/// Create a chain shape
/// @see b2ChainDef for details
CreateChain :: (bodyId: BodyId, def: *ChainDef) -> ChainId #foreign box2d "b2CreateChain";

/// Destroy a chain shape
DestroyChain :: (chainId: ChainId) -> void #foreign box2d "b2DestroyChain";

/// Get the world that owns this chain shape
Chain_GetWorld :: (chainId: ChainId) -> WorldId #foreign box2d "b2Chain_GetWorld";

/// Get the number of segments on this chain
Chain_GetSegmentCount :: (chainId: ChainId) -> s32 #foreign box2d "b2Chain_GetSegmentCount";

/// Fill a user array with chain segment shape ids up to the specified capacity. Returns
/// the actual number of segments returned.
Chain_GetSegments :: (chainId: ChainId, segmentArray: *ShapeId, capacity: s32) -> s32 #foreign box2d "b2Chain_GetSegments";

/// Set the chain material on all segments.
Chain_SetAllSurfaceMaterials :: (chainId: ChainId, material: *SurfaceMaterial) -> void #foreign box2d "b2Chain_SetAllSurfaceMaterials";

/// Set a chain material by segment index.
Chain_SetSurfaceMaterial :: (chainId: ChainId, material: *SurfaceMaterial, segmentIndex: s32) -> void #foreign box2d "b2Chain_SetSurfaceMaterial";

/// Get a chain material by segment index.
Chain_GetSurfaceMaterial :: (chainId: ChainId, segmentIndex: s32) -> SurfaceMaterial #foreign box2d "b2Chain_GetSurfaceMaterial";

/// Chain identifier validation. Provides validation for up to 64K allocations.
Chain_IsValid :: (id: ChainId) -> bool #foreign box2d "b2Chain_IsValid";

/// Destroy a joint.
DestroyJoint :: (jointId: JointId) -> void #foreign box2d "b2DestroyJoint";

/// Joint identifier validation. Provides validation for up to 64K allocations.
Joint_IsValid :: (id: JointId) -> bool #foreign box2d "b2Joint_IsValid";

/// Get the joint type
Joint_GetType :: (jointId: JointId) -> JointType #foreign box2d "b2Joint_GetType";

/// Get body A id on a joint
Joint_GetBodyA :: (jointId: JointId) -> BodyId #foreign box2d "b2Joint_GetBodyA";

/// Get body B id on a joint
Joint_GetBodyB :: (jointId: JointId) -> BodyId #foreign box2d "b2Joint_GetBodyB";

/// Get the world that owns this joint
Joint_GetWorld :: (jointId: JointId) -> WorldId #foreign box2d "b2Joint_GetWorld";

/// Set the local frame on bodyA
Joint_SetLocalFrameA :: (jointId: JointId, localFrame: Transform) -> void #foreign box2d "b2Joint_SetLocalFrameA";

/// Get the local frame on bodyA
Joint_GetLocalFrameA :: (jointId: JointId) -> Transform #foreign box2d "b2Joint_GetLocalFrameA";

/// Set the local frame on bodyB
Joint_SetLocalFrameB :: (jointId: JointId, localFrame: Transform) -> void #foreign box2d "b2Joint_SetLocalFrameB";

/// Get the local frame on bodyB
Joint_GetLocalFrameB :: (jointId: JointId) -> Transform #foreign box2d "b2Joint_GetLocalFrameB";

/// Toggle collision between connected bodies
Joint_SetCollideConnected :: (jointId: JointId, shouldCollide: bool) -> void #foreign box2d "b2Joint_SetCollideConnected";

/// Is collision allowed between connected bodies?
Joint_GetCollideConnected :: (jointId: JointId) -> bool #foreign box2d "b2Joint_GetCollideConnected";

/// Set the user data on a joint
Joint_SetUserData :: (jointId: JointId, userData: *void) -> void #foreign box2d "b2Joint_SetUserData";

/// Get the user data on a joint
Joint_GetUserData :: (jointId: JointId) -> *void #foreign box2d "b2Joint_GetUserData";

/// Wake the bodies connect to this joint
Joint_WakeBodies :: (jointId: JointId) -> void #foreign box2d "b2Joint_WakeBodies";

/// Get the current constraint force for this joint. Usually in Newtons.
Joint_GetConstraintForce :: (jointId: JointId) -> Vec2 #foreign box2d "b2Joint_GetConstraintForce";

/// Get the current constraint torque for this joint. Usually in Newton * meters.
Joint_GetConstraintTorque :: (jointId: JointId) -> float #foreign box2d "b2Joint_GetConstraintTorque";

/// Get the current linear separation error for this joint. Does not consider admissible movement. Usually in meters.
Joint_GetLinearSeparation :: (jointId: JointId) -> float #foreign box2d "b2Joint_GetLinearSeparation";

/// Get the current angular separation error for this joint. Does not consider admissible movement. Usually in meters.
Joint_GetAngularSeparation :: (jointId: JointId) -> float #foreign box2d "b2Joint_GetAngularSeparation";

/// Set the joint constraint tuning. Advanced feature.
/// @param jointId the joint
/// @param hertz the stiffness in Hertz (cycles per second)
/// @param dampingRatio the non-dimensional damping ratio (one for critical damping)
Joint_SetConstraintTuning :: (jointId: JointId, hertz: float, dampingRatio: float) -> void #foreign box2d "b2Joint_SetConstraintTuning";

/// Get the joint constraint tuning. Advanced feature.
Joint_GetConstraintTuning :: (jointId: JointId, hertz: *float, dampingRatio: *float) -> void #foreign box2d "b2Joint_GetConstraintTuning";

/// Set the force threshold for joint events (Newtons)
Joint_SetForceThreshold :: (jointId: JointId, threshold: float) -> void #foreign box2d "b2Joint_SetForceThreshold";

/// Get the force threshold for joint events (Newtons)
Joint_GetForceThreshold :: (jointId: JointId) -> float #foreign box2d "b2Joint_GetForceThreshold";

/// Set the torque threshold for joint events (N-m)
Joint_SetTorqueThreshold :: (jointId: JointId, threshold: float) -> void #foreign box2d "b2Joint_SetTorqueThreshold";

/// Get the torque threshold for joint events (N-m)
Joint_GetTorqueThreshold :: (jointId: JointId) -> float #foreign box2d "b2Joint_GetTorqueThreshold";

/// Create a distance joint
/// @see b2DistanceJointDef for details
CreateDistanceJoint :: (worldId: WorldId, def: *DistanceJointDef) -> JointId #foreign box2d "b2CreateDistanceJoint";

/// Set the rest length of a distance joint
/// @param jointId The id for a distance joint
/// @param length The new distance joint length
DistanceJoint_SetLength :: (jointId: JointId, length: float) -> void #foreign box2d "b2DistanceJoint_SetLength";

/// Get the rest length of a distance joint
DistanceJoint_GetLength :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetLength";

/// Enable/disable the distance joint spring. When disabled the distance joint is rigid.
DistanceJoint_EnableSpring :: (jointId: JointId, enableSpring: bool) -> void #foreign box2d "b2DistanceJoint_EnableSpring";

/// Is the distance joint spring enabled?
DistanceJoint_IsSpringEnabled :: (jointId: JointId) -> bool #foreign box2d "b2DistanceJoint_IsSpringEnabled";

/// Set the force range for the spring.
DistanceJoint_SetSpringForceRange :: (jointId: JointId, lowerForce: float, upperForce: float) -> void #foreign box2d "b2DistanceJoint_SetSpringForceRange";

/// Get the force range for the spring.
DistanceJoint_GetSpringForceRange :: (jointId: JointId, lowerForce: *float, upperForce: *float) -> void #foreign box2d "b2DistanceJoint_GetSpringForceRange";

/// Set the spring stiffness in Hertz
DistanceJoint_SetSpringHertz :: (jointId: JointId, hertz: float) -> void #foreign box2d "b2DistanceJoint_SetSpringHertz";

/// Set the spring damping ratio, non-dimensional
DistanceJoint_SetSpringDampingRatio :: (jointId: JointId, dampingRatio: float) -> void #foreign box2d "b2DistanceJoint_SetSpringDampingRatio";

/// Get the spring Hertz
DistanceJoint_GetSpringHertz :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetSpringHertz";

/// Get the spring damping ratio
DistanceJoint_GetSpringDampingRatio :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetSpringDampingRatio";

/// Get the current spring force.
DistanceJoint_GetSpringForce :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetSpringForce";

/// Enable joint limit. The limit only works if the joint spring is enabled. Otherwise the joint is rigid
/// and the limit has no effect.
DistanceJoint_EnableLimit :: (jointId: JointId, enableLimit: bool) -> void #foreign box2d "b2DistanceJoint_EnableLimit";

/// Is the distance joint limit enabled?
DistanceJoint_IsLimitEnabled :: (jointId: JointId) -> bool #foreign box2d "b2DistanceJoint_IsLimitEnabled";

/// Set the minimum and maximum length parameters of a distance joint
DistanceJoint_SetLengthRange :: (jointId: JointId, minLength: float, maxLength: float) -> void #foreign box2d "b2DistanceJoint_SetLengthRange";

/// Get the distance joint minimum length
DistanceJoint_GetMinLength :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetMinLength";

/// Get the distance joint maximum length
DistanceJoint_GetMaxLength :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetMaxLength";

/// Get the current length of a distance joint
DistanceJoint_GetCurrentLength :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetCurrentLength";

/// Enable/disable the distance joint motor
DistanceJoint_EnableMotor :: (jointId: JointId, enableMotor: bool) -> void #foreign box2d "b2DistanceJoint_EnableMotor";

/// Is the distance joint motor enabled?
DistanceJoint_IsMotorEnabled :: (jointId: JointId) -> bool #foreign box2d "b2DistanceJoint_IsMotorEnabled";

/// Set the distance joint motor speed, usually in meters per second
DistanceJoint_SetMotorSpeed :: (jointId: JointId, motorSpeed: float) -> void #foreign box2d "b2DistanceJoint_SetMotorSpeed";

/// Get the distance joint motor speed, usually in meters per second
DistanceJoint_GetMotorSpeed :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetMotorSpeed";

/// Set the distance joint maximum motor force, usually in newtons
DistanceJoint_SetMaxMotorForce :: (jointId: JointId, force: float) -> void #foreign box2d "b2DistanceJoint_SetMaxMotorForce";

/// Get the distance joint maximum motor force, usually in newtons
DistanceJoint_GetMaxMotorForce :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetMaxMotorForce";

/// Get the distance joint current motor force, usually in newtons
DistanceJoint_GetMotorForce :: (jointId: JointId) -> float #foreign box2d "b2DistanceJoint_GetMotorForce";

/// Create a filter joint.
/// @see b2FilterJointDef for details
CreateFilterJoint :: (worldId: WorldId, def: *FilterJointDef) -> JointId #foreign box2d "b2CreateFilterJoint";

/// Create a motor joint
/// @see b2MotorJointDef for details
CreateMotorJoint :: (worldId: WorldId, def: *MotorJointDef) -> JointId #foreign box2d "b2CreateMotorJoint";

/// Set the desired relative linear velocity in meters per second
MotorJoint_SetLinearVelocity :: (jointId: JointId, velocity: Vec2) -> void #foreign box2d "b2MotorJoint_SetLinearVelocity";

/// Get the desired relative linear velocity in meters per second
MotorJoint_GetLinearVelocity :: (jointId: JointId) -> Vec2 #foreign box2d "b2MotorJoint_GetLinearVelocity";

/// Set the desired relative angular velocity in radians per second
MotorJoint_SetAngularVelocity :: (jointId: JointId, velocity: float) -> void #foreign box2d "b2MotorJoint_SetAngularVelocity";

/// Get the desired relative angular velocity in radians per second
MotorJoint_GetAngularVelocity :: (jointId: JointId) -> float #foreign box2d "b2MotorJoint_GetAngularVelocity";

/// Set the motor joint maximum force, usually in newtons
MotorJoint_SetMaxVelocityForce :: (jointId: JointId, maxForce: float) -> void #foreign box2d "b2MotorJoint_SetMaxVelocityForce";

/// Get the motor joint maximum force, usually in newtons
MotorJoint_GetMaxVelocityForce :: (jointId: JointId) -> float #foreign box2d "b2MotorJoint_GetMaxVelocityForce";

/// Set the motor joint maximum torque, usually in newton-meters
MotorJoint_SetMaxVelocityTorque :: (jointId: JointId, maxTorque: float) -> void #foreign box2d "b2MotorJoint_SetMaxVelocityTorque";

/// Get the motor joint maximum torque, usually in newton-meters
MotorJoint_GetMaxVelocityTorque :: (jointId: JointId) -> float #foreign box2d "b2MotorJoint_GetMaxVelocityTorque";

/// Set the spring linear hertz stiffness
MotorJoint_SetLinearHertz :: (jointId: JointId, hertz: float) -> void #foreign box2d "b2MotorJoint_SetLinearHertz";

/// Get the spring linear hertz stiffness
MotorJoint_GetLinearHertz :: (jointId: JointId) -> float #foreign box2d "b2MotorJoint_GetLinearHertz";

/// Set the spring linear damping ratio. Use 1.0 for critical damping.
MotorJoint_SetLinearDampingRatio :: (jointId: JointId, damping: float) -> void #foreign box2d "b2MotorJoint_SetLinearDampingRatio";

/// Get the spring linear damping ratio.
MotorJoint_GetLinearDampingRatio :: (jointId: JointId) -> float #foreign box2d "b2MotorJoint_GetLinearDampingRatio";

/// Set the spring angular hertz stiffness
MotorJoint_SetAngularHertz :: (jointId: JointId, hertz: float) -> void #foreign box2d "b2MotorJoint_SetAngularHertz";

/// Get the spring angular hertz stiffness
MotorJoint_GetAngularHertz :: (jointId: JointId) -> float #foreign box2d "b2MotorJoint_GetAngularHertz";

/// Set the spring angular damping ratio. Use 1.0 for critical damping.
MotorJoint_SetAngularDampingRatio :: (jointId: JointId, damping: float) -> void #foreign box2d "b2MotorJoint_SetAngularDampingRatio";

/// Get the spring angular damping ratio.
MotorJoint_GetAngularDampingRatio :: (jointId: JointId) -> float #foreign box2d "b2MotorJoint_GetAngularDampingRatio";

/// Set the maximum spring force in newtons.
MotorJoint_SetMaxSpringForce :: (jointId: JointId, maxForce: float) -> void #foreign box2d "b2MotorJoint_SetMaxSpringForce";

/// Get the maximum spring force in newtons.
MotorJoint_GetMaxSpringForce :: (jointId: JointId) -> float #foreign box2d "b2MotorJoint_GetMaxSpringForce";

/// Set the maximum spring torque in newtons * meters
MotorJoint_SetMaxSpringTorque :: (jointId: JointId, maxTorque: float) -> void #foreign box2d "b2MotorJoint_SetMaxSpringTorque";

/// Get the maximum spring torque in newtons * meters
MotorJoint_GetMaxSpringTorque :: (jointId: JointId) -> float #foreign box2d "b2MotorJoint_GetMaxSpringTorque";

/// Create a mover joint
/// @see b2MoverJointDef for details
CreateMoverJoint :: (worldId: WorldId, def: *MoverJointDef) -> JointId #foreign box2d "b2CreateMoverJoint";

/// Set the desired relative linear velocity in meters per second
MoverJoint_SetLinearVelocity :: (jointId: JointId, velocity: Vec2) -> void #foreign box2d "b2MoverJoint_SetLinearVelocity";

/// Get the desired relative linear velocity in meters per second
MoverJoint_GetLinearVelocity :: (jointId: JointId) -> Vec2 #foreign box2d "b2MoverJoint_GetLinearVelocity";

/// Set the motor joint maximum force, usually in newtons
MoverJoint_SetMaxVelocityForce :: (jointId: JointId, maxForce: Vec2) -> void #foreign box2d "b2MoverJoint_SetMaxVelocityForce";

/// Get the motor joint maximum force, usually in newtons
MoverJoint_GetMaxVelocityForce :: (jointId: JointId) -> Vec2 #foreign box2d "b2MoverJoint_GetMaxVelocityForce";

/// Create a pog joint
/// @see b2PogoJointDef for details
CreatePogoJoint :: (worldId: WorldId, def: *PogoJointDef) -> JointId #foreign box2d "b2CreatePogoJoint";

/// Set the rest length of a pogo joint
/// @param jointId The id for a pogo joint
/// @param length The new pogo joint length
PogoJoint_SetRestLength :: (jointId: JointId, length: float) -> void #foreign box2d "b2PogoJoint_SetRestLength";

/// Get the rest length of a pogo joint
PogoJoint_GetRestLength :: (jointId: JointId) -> float #foreign box2d "b2PogoJoint_GetRestLength";

/// Set the spring stiffness in Hertz
PogoJoint_SetSpringHertz :: (jointId: JointId, hertz: float) -> void #foreign box2d "b2PogoJoint_SetSpringHertz";

/// Get the spring Hertz
PogoJoint_GetSpringHertz :: (jointId: JointId) -> float #foreign box2d "b2PogoJoint_GetSpringHertz";

/// Set the spring damping ratio, non-dimensional
PogoJoint_SetSpringDampingRatio :: (jointId: JointId, dampingRatio: float) -> void #foreign box2d "b2PogoJoint_SetSpringDampingRatio";

/// Get the spring damping ratio
PogoJoint_GetSpringDampingRatio :: (jointId: JointId) -> float #foreign box2d "b2PogoJoint_GetSpringDampingRatio";

/// Get the current length of the pogo.
PogoJoint_GetLength :: (jointId: JointId) -> float #foreign box2d "b2PogoJoint_GetLength";

/// Get the internal pogo velocity.
PogoJoint_GetVelocity :: (jointId: JointId) -> float #foreign box2d "b2PogoJoint_GetVelocity";

/// Get the internal pogo impulse.
PogoJoint_GetImpulse :: (jointId: JointId) -> float #foreign box2d "b2PogoJoint_GetImpulse";

/// Create a prismatic (slider) joint.
/// @see b2PrismaticJointDef for details
CreatePrismaticJoint :: (worldId: WorldId, def: *PrismaticJointDef) -> JointId #foreign box2d "b2CreatePrismaticJoint";

/// Enable/disable the joint spring.
PrismaticJoint_EnableSpring :: (jointId: JointId, enableSpring: bool) -> void #foreign box2d "b2PrismaticJoint_EnableSpring";

/// Is the prismatic joint spring enabled or not?
PrismaticJoint_IsSpringEnabled :: (jointId: JointId) -> bool #foreign box2d "b2PrismaticJoint_IsSpringEnabled";

/// Set the prismatic joint stiffness in Hertz.
/// This should usually be less than a quarter of the simulation rate. For example, if the simulation
/// runs at 60Hz then the joint stiffness should be 15Hz or less.
PrismaticJoint_SetSpringHertz :: (jointId: JointId, hertz: float) -> void #foreign box2d "b2PrismaticJoint_SetSpringHertz";

/// Get the prismatic joint stiffness in Hertz
PrismaticJoint_GetSpringHertz :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetSpringHertz";

/// Set the prismatic joint damping ratio (non-dimensional)
PrismaticJoint_SetSpringDampingRatio :: (jointId: JointId, dampingRatio: float) -> void #foreign box2d "b2PrismaticJoint_SetSpringDampingRatio";

/// Get the prismatic spring damping ratio (non-dimensional)
PrismaticJoint_GetSpringDampingRatio :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetSpringDampingRatio";

/// Set the prismatic joint spring target angle, usually in meters
PrismaticJoint_SetTargetTranslation :: (jointId: JointId, translation: float) -> void #foreign box2d "b2PrismaticJoint_SetTargetTranslation";

/// Get the prismatic joint spring target translation, usually in meters
PrismaticJoint_GetTargetTranslation :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetTargetTranslation";

/// Enable/disable a prismatic joint limit
PrismaticJoint_EnableLimit :: (jointId: JointId, enableLimit: bool) -> void #foreign box2d "b2PrismaticJoint_EnableLimit";

/// Is the prismatic joint limit enabled?
PrismaticJoint_IsLimitEnabled :: (jointId: JointId) -> bool #foreign box2d "b2PrismaticJoint_IsLimitEnabled";

/// Get the prismatic joint lower limit
PrismaticJoint_GetLowerLimit :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetLowerLimit";

/// Get the prismatic joint upper limit
PrismaticJoint_GetUpperLimit :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetUpperLimit";

/// Set the prismatic joint limits
PrismaticJoint_SetLimits :: (jointId: JointId, lower: float, upper: float) -> void #foreign box2d "b2PrismaticJoint_SetLimits";

/// Enable/disable a prismatic joint motor
PrismaticJoint_EnableMotor :: (jointId: JointId, enableMotor: bool) -> void #foreign box2d "b2PrismaticJoint_EnableMotor";

/// Is the prismatic joint motor enabled?
PrismaticJoint_IsMotorEnabled :: (jointId: JointId) -> bool #foreign box2d "b2PrismaticJoint_IsMotorEnabled";

/// Set the prismatic joint motor speed, usually in meters per second
PrismaticJoint_SetMotorSpeed :: (jointId: JointId, motorSpeed: float) -> void #foreign box2d "b2PrismaticJoint_SetMotorSpeed";

/// Get the prismatic joint motor speed, usually in meters per second
PrismaticJoint_GetMotorSpeed :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetMotorSpeed";

/// Set the prismatic joint maximum motor force, usually in newtons
PrismaticJoint_SetMaxMotorForce :: (jointId: JointId, force: float) -> void #foreign box2d "b2PrismaticJoint_SetMaxMotorForce";

/// Get the prismatic joint maximum motor force, usually in newtons
PrismaticJoint_GetMaxMotorForce :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetMaxMotorForce";

/// Get the prismatic joint current motor force, usually in newtons
PrismaticJoint_GetMotorForce :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetMotorForce";

/// Get the current joint translation, usually in meters.
PrismaticJoint_GetTranslation :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetTranslation";

/// Get the current joint translation speed, usually in meters per second.
PrismaticJoint_GetSpeed :: (jointId: JointId) -> float #foreign box2d "b2PrismaticJoint_GetSpeed";

/// Create a revolute joint
/// @see b2RevoluteJointDef for details
CreateRevoluteJoint :: (worldId: WorldId, def: *RevoluteJointDef) -> JointId #foreign box2d "b2CreateRevoluteJoint";

/// Enable/disable the revolute joint spring
RevoluteJoint_EnableSpring :: (jointId: JointId, enableSpring: bool) -> void #foreign box2d "b2RevoluteJoint_EnableSpring";

/// It the revolute angular spring enabled?
RevoluteJoint_IsSpringEnabled :: (jointId: JointId) -> bool #foreign box2d "b2RevoluteJoint_IsSpringEnabled";

/// Set the revolute joint spring stiffness in Hertz
RevoluteJoint_SetSpringHertz :: (jointId: JointId, hertz: float) -> void #foreign box2d "b2RevoluteJoint_SetSpringHertz";

/// Get the revolute joint spring stiffness in Hertz
RevoluteJoint_GetSpringHertz :: (jointId: JointId) -> float #foreign box2d "b2RevoluteJoint_GetSpringHertz";

/// Set the revolute joint spring damping ratio, non-dimensional
RevoluteJoint_SetSpringDampingRatio :: (jointId: JointId, dampingRatio: float) -> void #foreign box2d "b2RevoluteJoint_SetSpringDampingRatio";

/// Get the revolute joint spring damping ratio, non-dimensional
RevoluteJoint_GetSpringDampingRatio :: (jointId: JointId) -> float #foreign box2d "b2RevoluteJoint_GetSpringDampingRatio";

/// Set the revolute joint spring target angle, radians
RevoluteJoint_SetTargetAngle :: (jointId: JointId, angle: float) -> void #foreign box2d "b2RevoluteJoint_SetTargetAngle";

/// Get the revolute joint spring target angle, radians
RevoluteJoint_GetTargetAngle :: (jointId: JointId) -> float #foreign box2d "b2RevoluteJoint_GetTargetAngle";

/// Get the revolute joint current angle in radians relative to the reference angle
/// @see b2RevoluteJointDef::referenceAngle
RevoluteJoint_GetAngle :: (jointId: JointId) -> float #foreign box2d "b2RevoluteJoint_GetAngle";

/// Enable/disable the revolute joint limit
RevoluteJoint_EnableLimit :: (jointId: JointId, enableLimit: bool) -> void #foreign box2d "b2RevoluteJoint_EnableLimit";

/// Is the revolute joint limit enabled?
RevoluteJoint_IsLimitEnabled :: (jointId: JointId) -> bool #foreign box2d "b2RevoluteJoint_IsLimitEnabled";

/// Get the revolute joint lower limit in radians
RevoluteJoint_GetLowerLimit :: (jointId: JointId) -> float #foreign box2d "b2RevoluteJoint_GetLowerLimit";

/// Get the revolute joint upper limit in radians
RevoluteJoint_GetUpperLimit :: (jointId: JointId) -> float #foreign box2d "b2RevoluteJoint_GetUpperLimit";

/// Set the revolute joint limits in radians. It is expected that lower <= upper
/// and that -0.99 * B2_PI <= lower && upper <= -0.99 * B2_PI.
RevoluteJoint_SetLimits :: (jointId: JointId, lower: float, upper: float) -> void #foreign box2d "b2RevoluteJoint_SetLimits";

/// Enable/disable a revolute joint motor
RevoluteJoint_EnableMotor :: (jointId: JointId, enableMotor: bool) -> void #foreign box2d "b2RevoluteJoint_EnableMotor";

/// Is the revolute joint motor enabled?
RevoluteJoint_IsMotorEnabled :: (jointId: JointId) -> bool #foreign box2d "b2RevoluteJoint_IsMotorEnabled";

/// Set the revolute joint motor speed in radians per second
RevoluteJoint_SetMotorSpeed :: (jointId: JointId, motorSpeed: float) -> void #foreign box2d "b2RevoluteJoint_SetMotorSpeed";

/// Get the revolute joint motor speed in radians per second
RevoluteJoint_GetMotorSpeed :: (jointId: JointId) -> float #foreign box2d "b2RevoluteJoint_GetMotorSpeed";

/// Get the revolute joint current motor torque, usually in newton-meters
RevoluteJoint_GetMotorTorque :: (jointId: JointId) -> float #foreign box2d "b2RevoluteJoint_GetMotorTorque";

/// Set the revolute joint maximum motor torque, usually in newton-meters
RevoluteJoint_SetMaxMotorTorque :: (jointId: JointId, torque: float) -> void #foreign box2d "b2RevoluteJoint_SetMaxMotorTorque";

/// Get the revolute joint maximum motor torque, usually in newton-meters
RevoluteJoint_GetMaxMotorTorque :: (jointId: JointId) -> float #foreign box2d "b2RevoluteJoint_GetMaxMotorTorque";

/// Create a weld joint
/// @see b2WeldJointDef for details
CreateWeldJoint :: (worldId: WorldId, def: *WeldJointDef) -> JointId #foreign box2d "b2CreateWeldJoint";

/// Set the weld joint linear stiffness in Hertz. 0 is rigid.
WeldJoint_SetLinearHertz :: (jointId: JointId, hertz: float) -> void #foreign box2d "b2WeldJoint_SetLinearHertz";

/// Get the weld joint linear stiffness in Hertz
WeldJoint_GetLinearHertz :: (jointId: JointId) -> float #foreign box2d "b2WeldJoint_GetLinearHertz";

/// Set the weld joint linear damping ratio (non-dimensional)
WeldJoint_SetLinearDampingRatio :: (jointId: JointId, dampingRatio: float) -> void #foreign box2d "b2WeldJoint_SetLinearDampingRatio";

/// Get the weld joint linear damping ratio (non-dimensional)
WeldJoint_GetLinearDampingRatio :: (jointId: JointId) -> float #foreign box2d "b2WeldJoint_GetLinearDampingRatio";

/// Set the weld joint angular stiffness in Hertz. 0 is rigid.
WeldJoint_SetAngularHertz :: (jointId: JointId, hertz: float) -> void #foreign box2d "b2WeldJoint_SetAngularHertz";

/// Get the weld joint angular stiffness in Hertz
WeldJoint_GetAngularHertz :: (jointId: JointId) -> float #foreign box2d "b2WeldJoint_GetAngularHertz";

/// Set weld joint angular damping ratio, non-dimensional
WeldJoint_SetAngularDampingRatio :: (jointId: JointId, dampingRatio: float) -> void #foreign box2d "b2WeldJoint_SetAngularDampingRatio";

/// Get the weld joint angular damping ratio, non-dimensional
WeldJoint_GetAngularDampingRatio :: (jointId: JointId) -> float #foreign box2d "b2WeldJoint_GetAngularDampingRatio";

/// Create a wheel joint
/// @see b2WheelJointDef for details
CreateWheelJoint :: (worldId: WorldId, def: *WheelJointDef) -> JointId #foreign box2d "b2CreateWheelJoint";

/// Enable/disable the wheel joint spring
WheelJoint_EnableSpring :: (jointId: JointId, enableSpring: bool) -> void #foreign box2d "b2WheelJoint_EnableSpring";

/// Is the wheel joint spring enabled?
WheelJoint_IsSpringEnabled :: (jointId: JointId) -> bool #foreign box2d "b2WheelJoint_IsSpringEnabled";

/// Set the wheel joint stiffness in Hertz
WheelJoint_SetSpringHertz :: (jointId: JointId, hertz: float) -> void #foreign box2d "b2WheelJoint_SetSpringHertz";

/// Get the wheel joint stiffness in Hertz
WheelJoint_GetSpringHertz :: (jointId: JointId) -> float #foreign box2d "b2WheelJoint_GetSpringHertz";

/// Set the wheel joint damping ratio, non-dimensional
WheelJoint_SetSpringDampingRatio :: (jointId: JointId, dampingRatio: float) -> void #foreign box2d "b2WheelJoint_SetSpringDampingRatio";

/// Get the wheel joint damping ratio, non-dimensional
WheelJoint_GetSpringDampingRatio :: (jointId: JointId) -> float #foreign box2d "b2WheelJoint_GetSpringDampingRatio";

/// Enable/disable the wheel joint limit
WheelJoint_EnableLimit :: (jointId: JointId, enableLimit: bool) -> void #foreign box2d "b2WheelJoint_EnableLimit";

/// Is the wheel joint limit enabled?
WheelJoint_IsLimitEnabled :: (jointId: JointId) -> bool #foreign box2d "b2WheelJoint_IsLimitEnabled";

/// Get the wheel joint lower limit
WheelJoint_GetLowerLimit :: (jointId: JointId) -> float #foreign box2d "b2WheelJoint_GetLowerLimit";

/// Get the wheel joint upper limit
WheelJoint_GetUpperLimit :: (jointId: JointId) -> float #foreign box2d "b2WheelJoint_GetUpperLimit";

/// Set the wheel joint limits
WheelJoint_SetLimits :: (jointId: JointId, lower: float, upper: float) -> void #foreign box2d "b2WheelJoint_SetLimits";

/// Enable/disable the wheel joint motor
WheelJoint_EnableMotor :: (jointId: JointId, enableMotor: bool) -> void #foreign box2d "b2WheelJoint_EnableMotor";

/// Is the wheel joint motor enabled?
WheelJoint_IsMotorEnabled :: (jointId: JointId) -> bool #foreign box2d "b2WheelJoint_IsMotorEnabled";

/// Set the wheel joint motor speed in radians per second
WheelJoint_SetMotorSpeed :: (jointId: JointId, motorSpeed: float) -> void #foreign box2d "b2WheelJoint_SetMotorSpeed";

/// Get the wheel joint motor speed in radians per second
WheelJoint_GetMotorSpeed :: (jointId: JointId) -> float #foreign box2d "b2WheelJoint_GetMotorSpeed";

/// Set the wheel joint maximum motor torque, usually in newton-meters
WheelJoint_SetMaxMotorTorque :: (jointId: JointId, torque: float) -> void #foreign box2d "b2WheelJoint_SetMaxMotorTorque";

/// Get the wheel joint maximum motor torque, usually in newton-meters
WheelJoint_GetMaxMotorTorque :: (jointId: JointId) -> float #foreign box2d "b2WheelJoint_GetMaxMotorTorque";

/// Get the wheel joint current motor torque, usually in newton-meters
WheelJoint_GetMotorTorque :: (jointId: JointId) -> float #foreign box2d "b2WheelJoint_GetMotorTorque";

/// Contact identifier validation. Provides validation for up to 2^32 allocations.
Contact_IsValid :: (id: ContactId) -> bool #foreign box2d "b2Contact_IsValid";

/// Get the data for a contact. The manifold may have no points if the contact is not touching.
Contact_GetData :: (contactId: ContactId) -> ContactData #foreign box2d "b2Contact_GetData";

/// Replay a recording by re-running the engine and asserting recorded ids and state match.
/// @param data Recorded bytes.
/// @param size Number of recorded bytes
/// @param workerCount Worker count to use for replay. 0 uses the serial single-worker fallback.
/// @return true if replay completed without divergence, false on any mismatch
ValidateReplay :: (data: *void, size: s32, workerCount: s32) -> bool #foreign box2d "b2ValidateReplay";

Replay :: struct {}

/// Static metadata describing a recording, resolved once when the player opens the file.
ReplayInfo :: struct {
    frameCount:   s32; // total recorded steps
    workerCount:  s32; // worker count used for the replay world
    timeStep:     float; // dt of the recorded steps
    subStepCount: s32; // recorded sub-steps
    lengthScale:  float; // length units per meter in effect when recorded
    bounds:       AABB; // accumulated world bounds over the recording, zero-extent if unavailable
}

/// Open a recording for incremental playback and replay up to the first step. The player copies
/// the bytes, so you may free or destroy the source buffer immediately after this call.
/// @param data Recorded bytes
/// @param size Number of recorded bytes
/// @param workerCount Worker count for the replay world. 0 uses the serial single-worker fallback.
/// @return A player handle, or NULL if the recording is malformed
CreateReplay :: (data: *void, size: s32, workerCount: s32) -> *Replay #foreign box2d "b2CreateReplay";

/// Close a player and free its replay world and file buffer.
DestroyReplay :: (player: *Replay) -> void #foreign box2d "b2DestroyReplay";

/// Advance the replay by one recorded step.
/// @return true if a step executed, false once the end of the recording is reached
Replay_StepFrame :: (player: *Replay) -> bool #foreign box2d "b2Replay_StepFrame";

/// Get the id of the replayed world.
Replay_GetWorldId :: (player: *Replay) -> WorldId #foreign box2d "b2Replay_GetWorldId";

/// Rewind the player to the first step, recreating the replay world from the file.
Replay_Restart :: (player: *Replay) -> void #foreign box2d "b2Replay_Restart";

/// Seek to a recorded step. Seeking backward rewinds and re-runs from the start, so the
/// cost grows with the target frame. Clamps to the recording bounds.
Replay_SeekFrame :: (player: *Replay, targetFrame: s32) -> void #foreign box2d "b2Replay_SeekFrame";

/// Get the number of steps replayed so far.
Replay_GetFrame :: (player: *Replay) -> s32 #foreign box2d "b2Replay_GetFrame";

/// Get static metadata for the recording (frame count, recorded tuning, time).
Replay_GetInfo :: (player: *Replay) -> ReplayInfo #foreign box2d "b2Replay_GetInfo";

/// Returns true once the end of the recording has been reached.
Replay_IsAtEnd :: (player: *Replay) -> bool #foreign box2d "b2Replay_IsAtEnd";

/// Returns true if a recorded state hash failed to reproduce, meaning replay diverged.
Replay_HasDiverged :: (player: *Replay) -> bool #foreign box2d "b2Replay_HasDiverged";

/// Get the first step at which replay diverged, or -1 if it has not diverged.
Replay_GetDivergeFrame :: (player: *Replay) -> s32 #foreign box2d "b2Replay_GetDivergeFrame";

/// Tune the keyframe ring used to speed up backward seeking. A keyframe is a periodic snapshot the
/// player restores from instead of replaying from the start, trading memory for seek speed.
/// @param player the recording player
/// @param budgetBytes Memory cap for the kept snapshots. The spacing widens to stay under it.
/// @param minIntervalFrames Finest spacing between keyframes, in frames.
/// A zero budget or a non-positive interval keeps that value. Clears the existing ring, so call
/// Restart afterward to repopulate it under the new policy.
Replay_SetKeyframePolicy :: (player: *Replay, budgetBytes: u64, minIntervalFrames: s32) -> void #foreign box2d "b2Replay_SetKeyframePolicy";

/// Get the keyframe memory budget in bytes.
Replay_GetKeyframeBudget :: (player: *Replay) -> u64 #foreign box2d "b2Replay_GetKeyframeBudget";

/// Get the finest keyframe spacing in frames.
Replay_GetKeyframeMinInterval :: (player: *Replay) -> s32 #foreign box2d "b2Replay_GetKeyframeMinInterval";

/// Get the current keyframe spacing in frames. Starts at the min interval and doubles as the ring
/// evicts to stay under budget, so it reflects the effective backward-seek granularity right now.
Replay_GetKeyframeInterval :: (player: *Replay) -> s32 #foreign box2d "b2Replay_GetKeyframeInterval";

/// Get the memory currently held by keyframe snapshots, in bytes.
Replay_GetKeyframeBytes :: (player: *Replay) -> u64 #foreign box2d "b2Replay_GetKeyframeBytes";

/// Draw spatial queries recorded during the most recently replayed frame.
/// Call after b2World_Draw so queries are layered on top of the world.
/// @param player A valid player handle
/// @param draw Debug draw callbacks. NULL draw function pointers are skipped.
/// @param queryIndex Index into the frame's queries to draw, or -1 to draw all of them.
Replay_DrawFrameQueries :: (player: *Replay, draw: *DebugDraw, queryIndex: s32) -> void #foreign box2d "b2Replay_DrawFrameQueries";

/// The kind of a recorded spatial query, matching the public query and cast functions.
ReplayQueryType :: enum s32 {
    OverlapAABB    :: 0;
    OverlapShape   :: 1;
    CastRay        :: 2;
    CastShape      :: 3;
    CollideMover   :: 4;
    CastRayClosest :: 5;
    CastMover      :: 6;
    ShapeTestPoint :: 7;
    ShapeRayCast   :: 8;

    b2_replayQueryOverlapAABB    :: OverlapAABB;
    b2_replayQueryOverlapShape   :: OverlapShape;
    b2_replayQueryCastRay        :: CastRay;
    b2_replayQueryCastShape      :: CastShape;
    b2_replayQueryCollideMover   :: CollideMover;
    b2_replayQueryCastRayClosest :: CastRayClosest;
    b2_replayQueryCastMover      :: CastMover;
    b2_replayQueryShapeTestPoint :: ShapeTestPoint;
    b2_replayQueryShapeRayCast   :: ShapeRayCast;
}

/// A spatial query recorded during a replayed frame, exposed for inspection.
ReplayQueryInfo :: struct {
    type:        ReplayQueryType;
    filter:      QueryFilter; // zeroed for the shape local query types
    aabb:        AABB; // overlap AABB, relative to origin
    origin:      Pos; // query origin
    translation: Vec2; // ray and cast translation
    shape:       ShapeId; // target shape for the shape local query types
    hitCount:    s32; // number of recorded results
}

/// One result of a recorded spatial query.
ReplayQueryHit :: struct {
    shape:    ShapeId;
    point:    Pos;
    normal:   Vec2;
    fraction: float;
}

/// Get the number of spatial queries recorded for the most recently replayed frame.
Replay_GetFrameQueryCount :: (player: *Replay) -> s32 #foreign box2d "b2Replay_GetFrameQueryCount";

/// Get a recorded query from the most recently replayed frame by index.
Replay_GetFrameQuery :: (player: *Replay, index: s32) -> ReplayQueryInfo #foreign box2d "b2Replay_GetFrameQuery";

/// Get one result of a recorded query from the most recently replayed frame.
Replay_GetFrameQueryHit :: (player: *Replay, queryIndex: s32, hitIndex: s32) -> ReplayQueryHit #foreign box2d "b2Replay_GetFrameQueryHit";

/// Get the number of body slots tracked for the outliner. This is the creation-order span and
/// includes holes for destroyed bodies, so it only grows as the replay advances.
Replay_GetBodyCount :: (player: *Replay) -> s32 #foreign box2d "b2Replay_GetBodyCount";

/// Get a tracked body by creation ordinal. Returns b2_nullBodyId for a destroyed slot, an ordinal not
/// yet reached at the current frame, or an out-of-range index. Validate with b2Body_IsValid.
Replay_GetBodyId :: (player: *Replay, index: s32) -> BodyId #foreign box2d "b2Replay_GetBodyId";

#scope_file

box2d :: #library,no_dll "../out/box2d";
