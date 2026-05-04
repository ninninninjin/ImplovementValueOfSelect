import Foundation

@Observable
class FriendViewModel {
    var friendRecords: [FriendRecord] = []
    var friends: [AppUser] = []
    var pendingRequests: [Friendship] = []
    var searchResults: [AppUser] = []
    var searchQuery = ""
    var isLoading = false

    func fetch(userId: UUID) async {
        isLoading = true
        friends = (try? await FriendRepository.fetchFriends(userId: userId)) ?? []
        let friendIds = friends.map(\.id)
        friendRecords = (try? await FriendRepository.fetchFriendRecords(friendIds: friendIds)) ?? []
        pendingRequests = (try? await FriendRepository.fetchPendingRequests(userId: userId)) ?? []
        isLoading = false
    }

    func searchUsers(query: String) async {
        guard query.count >= 2 else { searchResults = []; return }
        searchResults = (try? await UserRepository.search(username: query)) ?? []
    }

    func sendRequest(from requesterId: UUID, to addresseeId: UUID) async {
        try? await FriendRepository.sendRequest(requesterId: requesterId, addresseeId: addresseeId)
    }

    func acceptRequest(friendshipId: UUID, userId: UUID) async {
        try? await FriendRepository.acceptRequest(friendshipId: friendshipId)
        await fetch(userId: userId)
    }
}
