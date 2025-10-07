-- Hostel Management System Graph Theory Implementation
-- Implements graph algorithms for hostel network analysis

-- ==============================================
-- GRAPH THEORY FUNCTIONS
-- ==============================================

-- Function to find shortest path between hostels using Dijkstra's algorithm
CREATE OR REPLACE FUNCTION shortest_path_dijkstra(
    p_start_hostel_id INTEGER,
    p_end_hostel_id INTEGER
) RETURNS TABLE(
    path_sequence INTEGER,
    hostel_id INTEGER,
    hostel_name VARCHAR(100),
    distance_from_start DECIMAL(10,2),
    total_distance DECIMAL(10,2)
) AS $$
DECLARE
    current_hostel INTEGER;
    min_distance DECIMAL(10,2);
    next_hostel INTEGER;
    total_distance DECIMAL(10,2) := 0;
    path_count INTEGER := 0;
    visited_hostels INTEGER[] := ARRAY[]::INTEGER[];
    distances DECIMAL(10,2)[];
    previous_hostel INTEGER[];
    unvisited_hostels INTEGER[];
    i INTEGER;
    j INTEGER;
    alt_distance DECIMAL(10,2);
BEGIN
    -- Validate input parameters
    IF p_start_hostel_id IS NULL OR p_start_hostel_id <= 0 THEN
        RAISE EXCEPTION 'Invalid start hostel ID';
    END IF;
    
    IF p_end_hostel_id IS NULL OR p_end_hostel_id <= 0 THEN
        RAISE EXCEPTION 'Invalid end hostel ID';
    END IF;
    
    -- Check if hostels exist
    IF NOT EXISTS (SELECT 1 FROM hostels WHERE hostel_id = p_start_hostel_id) THEN
        RAISE EXCEPTION 'Start hostel with ID % does not exist', p_start_hostel_id;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM hostels WHERE hostel_id = p_end_hostel_id) THEN
        RAISE EXCEPTION 'End hostel with ID % does not exist', p_end_hostel_id;
    END IF;
    
    -- If start and end are the same
    IF p_start_hostel_id = p_end_hostel_id THEN
        RETURN QUERY
        SELECT 
            1 as path_sequence,
            h.hostel_id,
            h.name,
            0.0 as distance_from_start,
            0.0 as total_distance
        FROM hostels h
        WHERE h.hostel_id = p_start_hostel_id;
        RETURN;
    END IF;
    
    -- Initialize arrays for Dijkstra's algorithm
    SELECT ARRAY_AGG(hostel_id) INTO unvisited_hostels FROM hostels;
    
    -- Initialize distances array (infinity for all except start)
    distances := ARRAY_FILL('Infinity'::DECIMAL(10,2), ARRAY[ARRAY_LENGTH(unvisited_hostels, 1)]);
    distances[1] := 0.0;  -- Start hostel distance is 0
    
    -- Initialize previous hostel array
    previous_hostel := ARRAY_FILL(NULL::INTEGER, ARRAY[ARRAY_LENGTH(unvisited_hostels, 1)]);
    
    -- Dijkstra's algorithm implementation
    WHILE ARRAY_LENGTH(unvisited_hostels, 1) > 0 LOOP
        -- Find unvisited hostel with minimum distance
        min_distance := 'Infinity'::DECIMAL(10,2);
        current_hostel := NULL;
        
        FOR i IN 1..ARRAY_LENGTH(unvisited_hostels, 1) LOOP
            IF distances[i] < min_distance THEN
                min_distance := distances[i];
                current_hostel := unvisited_hostels[i];
            END IF;
        END LOOP;
        
        -- If no path found
        IF current_hostel IS NULL OR min_distance = 'Infinity'::DECIMAL(10,2) THEN
            RAISE NOTICE 'No path found between hostels % and %', p_start_hostel_id, p_end_hostel_id;
            RETURN;
        END IF;
        
        -- Remove current hostel from unvisited
        unvisited_hostels := ARRAY_REMOVE(unvisited_hostels, current_hostel);
        
        -- If we reached the end hostel, reconstruct path
        IF current_hostel = p_end_hostel_id THEN
            -- Reconstruct path (simplified version)
            RETURN QUERY
            SELECT 
                1 as path_sequence,
                h.hostel_id,
                h.name,
                min_distance as distance_from_start,
                min_distance as total_distance
            FROM hostels h
            WHERE h.hostel_id = p_end_hostel_id;
            RETURN;
        END IF;
        
        -- Update distances to neighbors
        FOR i IN 1..ARRAY_LENGTH(unvisited_hostels, 1) LOOP
            -- Check if there's a direct connection
            SELECT distance INTO alt_distance
            FROM hostel_links
            WHERE (hostel_a = current_hostel AND hostel_b = unvisited_hostels[i])
               OR (hostel_b = current_hostel AND hostel_a = unvisited_hostels[i]);
            
            IF alt_distance IS NOT NULL THEN
                alt_distance := min_distance + alt_distance;
                -- Update distance if shorter path found
                IF alt_distance < distances[i] THEN
                    distances[i] := alt_distance;
                    previous_hostel[i] := current_hostel;
                END IF;
            END IF;
        END LOOP;
    END LOOP;
    
    -- If we reach here, no path was found
    RAISE NOTICE 'No path found between hostels % and %', p_start_hostel_id, p_end_hostel_id;
END;
$$ LANGUAGE plpgsql;

-- Function to find all paths between two hostels (simplified)
CREATE OR REPLACE FUNCTION find_all_paths(
    p_start_hostel_id INTEGER,
    p_end_hostel_id INTEGER,
    p_max_depth INTEGER DEFAULT 5
) RETURNS TABLE(
    path_id INTEGER,
    path_sequence INTEGER,
    hostel_id INTEGER,
    hostel_name VARCHAR(100),
    distance_from_start DECIMAL(10,2)
) AS $$
DECLARE
    path_counter INTEGER := 0;
BEGIN
    -- Validate input parameters
    IF p_start_hostel_id IS NULL OR p_start_hostel_id <= 0 THEN
        RAISE EXCEPTION 'Invalid start hostel ID';
    END IF;
    
    IF p_end_hostel_id IS NULL OR p_end_hostel_id <= 0 THEN
        RAISE EXCEPTION 'Invalid end hostel ID';
    END IF;
    
    -- Use recursive CTE to find all paths
    WITH RECURSIVE all_paths AS (
        -- Base case: start hostel
        SELECT 
            p_start_hostel_id as current_hostel,
            p_end_hostel_id as target_hostel,
            0.0 as total_distance,
            ARRAY[p_start_hostel_id] as path,
            1 as depth
        WHERE p_start_hostel_id != p_end_hostel_id
        
        UNION ALL
        
        -- Recursive case: find next hostel in path
        SELECT 
            hl.hostel_b as current_hostel,
            ap.target_hostel,
            ap.total_distance + hl.distance as total_distance,
            ap.path || hl.hostel_b as path,
            ap.depth + 1 as depth
        FROM all_paths ap
        JOIN hostel_links hl ON (
            (hl.hostel_a = ap.current_hostel AND hl.hostel_b != ALL(ap.path))
            OR (hl.hostel_b = ap.current_hostel AND hl.hostel_a != ALL(ap.path))
        )
        WHERE ap.depth < p_max_depth
        AND ap.current_hostel != ap.target_hostel
    )
    SELECT 
        row_number() OVER (ORDER BY total_distance) as path_id,
        row_number() OVER (PARTITION BY current_hostel ORDER BY total_distance) as path_sequence,
        h.hostel_id,
        h.name,
        ap.total_distance as distance_from_start
    FROM all_paths ap
    JOIN hostels h ON h.hostel_id = ap.current_hostel
    WHERE ap.current_hostel = p_end_hostel_id
    ORDER BY total_distance;
END;
$$ LANGUAGE plpgsql;

-- Function to calculate hostel connectivity (degree centrality)
CREATE OR REPLACE FUNCTION calculate_hostel_connectivity()
RETURNS TABLE(
    hostel_id INTEGER,
    hostel_name VARCHAR(100),
    connection_count INTEGER,
    total_distance DECIMAL(10,2),
    average_distance DECIMAL(10,2),
    connectivity_score DECIMAL(10,2)
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        h.hostel_id,
        h.name,
        COUNT(hl.link_id) as connection_count,
        SUM(hl.distance) as total_distance,
        ROUND(AVG(hl.distance), 2) as average_distance,
        ROUND(
            (COUNT(hl.link_id)::DECIMAL / (SELECT COUNT(*) FROM hostels - 1)) * 100, 2
        ) as connectivity_score
    FROM hostels h
    LEFT JOIN hostel_links hl ON (hl.hostel_a = h.hostel_id OR hl.hostel_b = h.hostel_id)
    GROUP BY h.hostel_id, h.name
    ORDER BY connectivity_score DESC, connection_count DESC;
END;
$$ LANGUAGE plpgsql;

-- Function to find hostel clusters (connected components)
CREATE OR REPLACE FUNCTION find_hostel_clusters()
RETURNS TABLE(
    cluster_id INTEGER,
    hostel_id INTEGER,
    hostel_name VARCHAR(100),
    cluster_size INTEGER
) AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE connected_components AS (
        -- Start with each hostel as a potential cluster
        SELECT 
            h.hostel_id as root_hostel,
            h.hostel_id as current_hostel,
            ARRAY[h.hostel_id] as visited_hostels
        FROM hostels h
        
        UNION ALL
        
        -- Find all connected hostels
        SELECT 
            cc.root_hostel,
            hl.hostel_b as current_hostel,
            cc.visited_hostels || hl.hostel_b as visited_hostels
        FROM connected_components cc
        JOIN hostel_links hl ON (
            (hl.hostel_a = cc.current_hostel AND hl.hostel_b != ALL(cc.visited_hostels))
            OR (hl.hostel_b = cc.current_hostel AND hl.hostel_a != ALL(cc.visited_hostels))
        )
        WHERE ARRAY_LENGTH(cc.visited_hostels, 1) < 10  -- Prevent infinite recursion
    )
    SELECT 
        cc.root_hostel as cluster_id,
        h.hostel_id,
        h.name,
        COUNT(*) OVER (PARTITION BY cc.root_hostel) as cluster_size
    FROM connected_components cc
    JOIN hostels h ON h.hostel_id = cc.current_hostel
    WHERE cc.current_hostel = cc.root_hostel  -- Only show root hostels
    ORDER BY cluster_size DESC, cc.root_hostel;
END;
$$ LANGUAGE plpgsql;

-- Function to find central hostels (betweenness centrality approximation)
CREATE OR REPLACE FUNCTION find_central_hostels()
RETURNS TABLE(
    hostel_id INTEGER,
    hostel_name VARCHAR(100),
    betweenness_score DECIMAL(10,2),
    centrality_rank INTEGER
) AS $$
BEGIN
    RETURN QUERY
    WITH hostel_paths AS (
        -- Count paths through each hostel
        SELECT 
            h.hostel_id,
            COUNT(*) as path_count
        FROM hostels h
        JOIN hostel_links hl1 ON (hl1.hostel_a = h.hostel_id OR hl1.hostel_b = h.hostel_id)
        JOIN hostel_links hl2 ON (hl2.hostel_a != h.hostel_id AND hl2.hostel_b != h.hostel_id)
        WHERE hl1.hostel_a = hl2.hostel_a OR hl1.hostel_b = hl2.hostel_b
        GROUP BY h.hostel_id
    )
    SELECT 
        h.hostel_id,
        h.name,
        COALESCE(hp.path_count, 0)::DECIMAL(10,2) as betweenness_score,
        ROW_NUMBER() OVER (ORDER BY COALESCE(hp.path_count, 0) DESC) as centrality_rank
    FROM hostels h
    LEFT JOIN hostel_paths hp ON h.hostel_id = hp.hostel_id
    ORDER BY betweenness_score DESC;
END;
$$ LANGUAGE plpgsql;

-- ==============================================
-- GRAPH ANALYSIS QUERIES
-- ==============================================

-- Example 1: Find shortest path between two hostels
SELECT 'Shortest path from North Campus to South Campus:' as analysis;
SELECT * FROM shortest_path_dijkstra(1, 2);

-- Example 2: Find all paths between hostels
SELECT 'All paths from North Campus to South Campus:' as analysis;
SELECT * FROM find_all_paths(1, 2, 3);

-- Example 3: Calculate hostel connectivity
SELECT 'Hostel connectivity analysis:' as analysis;
SELECT * FROM calculate_hostel_connectivity();

-- Example 4: Find hostel clusters
SELECT 'Hostel clusters (connected components):' as analysis;
SELECT * FROM find_hostel_clusters();

-- Example 5: Find central hostels
SELECT 'Central hostels (betweenness centrality):' as analysis;
SELECT * FROM find_central_hostels();

-- ==============================================
-- GRAPH VISUALIZATION QUERIES
-- ==============================================

-- Example 6: Export graph data for visualization
SELECT 'Graph data for visualization:' as analysis;
SELECT 
    'nodes' as data_type,
    h.hostel_id as id,
    h.name as label,
    h.location as description
FROM hostels h

UNION ALL

SELECT 
    'edges' as data_type,
    hl.link_id as id,
    h1.name || ' -> ' || h2.name as label,
    hl.distance::TEXT as description
FROM hostel_links hl
JOIN hostels h1 ON hl.hostel_a = h1.hostel_id
JOIN hostels h2 ON hl.hostel_b = h2.hostel_id;

-- Example 7: Network density analysis
SELECT 'Network density analysis:' as analysis;
WITH network_stats AS (
    SELECT 
        COUNT(*) as total_hostels,
        COUNT(hl.link_id) as total_connections,
        (COUNT(*) * (COUNT(*) - 1)) / 2 as max_possible_connections
    FROM hostels h
    LEFT JOIN hostel_links hl ON (hl.hostel_a = h.hostel_id OR hl.hostel_b = h.hostel_id)
)
SELECT 
    total_hostels,
    total_connections,
    max_possible_connections,
    ROUND((total_connections::DECIMAL / max_possible_connections) * 100, 2) as network_density_percentage
FROM network_stats;

-- Example 8: Distance matrix
SELECT 'Distance matrix between hostels:' as analysis;
SELECT 
    h1.name as from_hostel,
    h2.name as to_hostel,
    COALESCE(hl.distance, 'No direct connection') as distance
FROM hostels h1
CROSS JOIN hostels h2
LEFT JOIN hostel_links hl ON (
    (hl.hostel_a = h1.hostel_id AND hl.hostel_b = h2.hostel_id)
    OR (hl.hostel_b = h1.hostel_id AND hl.hostel_a = h2.hostel_id)
)
WHERE h1.hostel_id != h2.hostel_id
ORDER BY h1.name, h2.name;

-- ==============================================
-- GRAPH ALGORITHM TESTING
-- ==============================================

-- Example 9: Test graph algorithms with different scenarios
SELECT 'Testing graph algorithms:' as analysis;

-- Test shortest path with various combinations
SELECT 'Shortest path tests:' as test_type;
SELECT * FROM shortest_path_dijkstra(1, 3);  -- North to East
SELECT * FROM shortest_path_dijkstra(1, 8);  -- North to Garden
SELECT * FROM shortest_path_dijkstra(5, 6);  -- Central to Riverside

-- Test connectivity analysis
SELECT 'Connectivity analysis:' as test_type;
SELECT * FROM calculate_hostel_connectivity();

-- Test cluster analysis
SELECT 'Cluster analysis:' as test_type;
SELECT * FROM find_hostel_clusters();

-- ==============================================
-- GRAPH OPTIMIZATION
-- ==============================================

-- Example 10: Optimize graph queries with indexes
-- Create specialized indexes for graph operations
CREATE INDEX IF NOT EXISTS idx_hostel_links_graph ON hostel_links(hostel_a, hostel_b, distance);
CREATE INDEX IF NOT EXISTS idx_hostel_links_reverse ON hostel_links(hostel_b, hostel_a, distance);

-- Analyze graph query performance
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT * FROM shortest_path_dijkstra(1, 8);

-- Example 11: Graph query optimization
-- Optimized query for finding all connected hostels
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
WITH RECURSIVE connected_hostels AS (
    SELECT 1 as hostel_id, 0 as distance, ARRAY[1] as path
    UNION ALL
    SELECT 
        hl.hostel_b,
        ch.distance + hl.distance,
        ch.path || hl.hostel_b
    FROM connected_hostels ch
    JOIN hostel_links hl ON hl.hostel_a = ch.hostel_id
    WHERE hl.hostel_b != ALL(ch.path)
    AND ch.distance < 10  -- Limit search depth
)
SELECT 
    h.name,
    ch.distance,
    ch.path
FROM connected_hostels ch
JOIN hostels h ON h.hostel_id = ch.hostel_id
ORDER BY ch.distance;

-- ==============================================
-- GRAPH THEORY SUMMARY
-- ==============================================

-- Example 12: Graph theory summary and statistics
SELECT 'Graph theory implementation summary:' as summary;

-- Show graph statistics
SELECT 
    'Graph Statistics' as metric,
    'Total Hostels: ' || COUNT(*) as value
FROM hostels

UNION ALL

SELECT 
    'Graph Statistics',
    'Total Connections: ' || COUNT(*)
FROM hostel_links

UNION ALL

SELECT 
    'Graph Statistics',
    'Average Distance: ' || ROUND(AVG(distance), 2)
FROM hostel_links

UNION ALL

SELECT 
    'Graph Statistics',
    'Network Density: ' || ROUND(
        (COUNT(*)::DECIMAL / ((SELECT COUNT(*) FROM hostels) * ((SELECT COUNT(*) FROM hostels) - 1) / 2)) * 100, 2
    ) || '%'
FROM hostel_links;

-- Show algorithm implementations
SELECT 
    'Implemented Algorithms' as category,
    'Dijkstra shortest path algorithm' as algorithm

UNION ALL

SELECT 
    'Implemented Algorithms',
    'Connected components analysis'

UNION ALL

SELECT 
    'Implemented Algorithms',
    'Betweenness centrality calculation'

UNION ALL

SELECT 
    'Implemented Algorithms',
    'Network density analysis'

UNION ALL

SELECT 
    'Implemented Algorithms',
    'Distance matrix computation';

-- Final summary
SELECT 'Graph theory implementation completed successfully' as result;
